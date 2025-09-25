import pandas as pd
import numpy as np
from sklearn.model_selection import train_test_split
from sklearn.preprocessing import LabelEncoder
from xgboost import XGBClassifier
import joblib
import warnings
import os
import re
from fastapi import FastAPI, HTTPException
from pydantic import BaseModel, Field

# Suppress warnings
warnings.filterwarnings("ignore", category=UserWarning)

# ----- PART 0: AUTOMATED ECONOMIC DATA PREPARATION -----
def create_economic_dataset(price_path="crop_price.csv", yield_path="yield_calculation.csv"):
    """
    Processes raw price and yield CSVs to create a clean, aggregated economic dataset.
    """
    print("\n--- Preparing Economic Dataset from Raw Files ---")
    try:
        price_df = pd.read_csv(price_path)
        yield_df = pd.read_csv(yield_path)
    except FileNotFoundError as e:
        print(f"Error: {e}. Ensure raw data files are present.")
        return False

    # 1. Process Price Data
    price_df['commodity'] = price_df['commodity'].str.lower().apply(lambda x: re.sub(r'\s*\([^)]*\)', '', x))
    avg_price_df = price_df.groupby('commodity')['modal_price'].mean().reset_index()
    avg_price_df.rename(columns={'commodity': 'crop', 'modal_price': 'price_per_ton_inr'}, inplace=True)
    avg_price_df['price_per_ton_inr'] = avg_price_df['price_per_ton_inr'] * 10

    # 2. Process Yield Data
    yield_df['Crop'] = yield_df['Crop'].str.lower()
    yield_df = yield_df[yield_df['Season'] == 'Total'].copy()

    yield_cols = {}
    for year in ['2020-21', '2021-22']:
        if f'Production-{year}' in yield_df.columns and f'Area-{year}' in yield_df.columns:
            prod_col = pd.to_numeric(yield_df[f'Production-{year}'], errors='coerce')
            area_col = pd.to_numeric(yield_df[f'Area-{year}'], errors='coerce')
            yield_cols[f'yield_{year}'] = (prod_col / area_col).fillna(0)

    yield_df['avg_yield_tons_per_hectare'] = pd.DataFrame(yield_cols).mean(axis=1)
    avg_yield_df = yield_df[['Crop', 'avg_yield_tons_per_hectare']].rename(columns={'Crop': 'crop'})

    # 3. Merge Price and Yield Data
    eco_df = pd.merge(avg_price_df, avg_yield_df, on='crop', how='inner')
    eco_df = eco_df.dropna()
    
    # 4. Estimate Cost Data (IMPORTANT ASSUMPTION)
    eco_df['cost_per_hectare_inr'] = (eco_df['price_per_ton_inr'] * eco_df['avg_yield_tons_per_hectare']) * 0.60

    eco_df.to_csv("crop_economics.csv", index=False)
    print("Successfully created 'crop_economics.csv'")
    return True

# ----- PART 1: TRAIN AGRONOMIC MODEL -----
def train_general_model():
    print("\n--- Training General Agronomic Model ---")
    try:
        df = pd.read_csv("Crop_recommendation.csv")
        fertility_df = pd.read_csv("Crop_fertility.csv")
    except FileNotFoundError as e:
        print(f"Error: {e}. Please ensure original CSV files are present.")
        return

    df = df.rename(columns={'label': 'best crop'})
    df = pd.merge(df, fertility_df, on='best crop', how='left')
    df.columns = [col.strip().lower() for col in df.columns]

    le = {'fertility_impact': LabelEncoder(), 'best crop': LabelEncoder()}
    df['fertility_impact'] = le['fertility_impact'].fit_transform(df['fertility_impact'])
    df['best crop'] = le['best crop'].fit_transform(df['best crop'])

    X = df.drop("best crop", axis=1)
    y = df["best crop"]
    X_train, X_test, y_train, y_test = train_test_split(X, y, test_size=0.2, random_state=42, stratify=y)

    model = XGBClassifier(eval_metric="mlogloss", use_label_encoder=False)
    model.fit(X_train, y_train)
    print(f"Model Accuracy: {model.score(X_test, y_test)*100:.2f}%")

    joblib.dump(model, "general_crop_model.pkl")
    joblib.dump(le, "general_encoders.pkl")
    print("General model and encoders saved.")

# ----- PART 2: HOLISTIC RECOMMENDATION ENGINE -----
def get_holistic_recommendation(soil_data, land_hectares, economic_data_path, probability_threshold=0.05):
    print("\n--- Running Holistic Recommendation Engine ---")
    try:
        model = joblib.load("general_crop_model.pkl")
        encoders = joblib.load("general_encoders.pkl")
        eco_df = pd.read_csv(economic_data_path)
    except FileNotFoundError:
        print(f"ERROR: Could not load necessary files. Please run the script from the beginning.")
        return None

    new_df = pd.DataFrame(soil_data)
    new_df['fertility_impact'] = encoders['fertility_impact'].transform(new_df['fertility_impact'])
    
    probabilities = model.predict_proba(new_df)[0]
    
    feasible_crops = []
    for i, prob in enumerate(probabilities):
        if prob >= probability_threshold:
            crop_name = encoders['best crop'].inverse_transform([i])[0]
            feasible_crops.append({'crop': crop_name, 'feasibility_score': prob})
    
    # --- ADDED CODE FOR BIAS CHECKING ---
    print(f"\n[DEBUG] Found {len(feasible_crops)} crops that meet the agronomic feasibility threshold.")
    
    print(f"Found {len(feasible_crops)} feasible crops with >{probability_threshold*100:.0f}% probability.")
    if not feasible_crops:
        print("No suitable crops found for the given conditions.")
        return None

    results = []
    # Use a set to keep track of crops already added to avoid duplicates
    unique_crops = set()
    
    # Iterate through feasible crops sorted by probability (highest first)
    sorted_feasible = sorted(feasible_crops, key=lambda x: x['feasibility_score'], reverse=True)

    for crop_info in sorted_feasible:
        crop_name = crop_info['crop']
        
        # Check if crop has already been processed and only get the top 3
        if crop_name in unique_crops or len(results) >= 3:
            continue
            
        eco_data = eco_df[eco_df['crop'] == crop_name]
        
        if not eco_data.empty:
            price = eco_data['price_per_ton_inr'].values[0]
            yield_ = eco_data['avg_yield_tons_per_hectare'].values[0]
            cost = eco_data['cost_per_hectare_inr'].values[0]
            
            potential_revenue = price * yield_
            potential_profit_per_hectare = potential_revenue - cost
            total_potential_profit = potential_profit_per_hectare * land_hectares
            
            crop_info['profit_per_hectare'] = float(potential_profit_per_hectare)
            crop_info['total_profit'] = float(total_potential_profit)
            
            results.append(crop_info)
            unique_crops.add(crop_name)

    if not results:
        print("Could not perform economic analysis. Check if crop names match the recommendations.")
        return None

    # Sort results by total profit to find the most profitable top 3
    final_sorted_results = sorted(results, key=lambda x: x['total_profit'], reverse=True)
    return final_sorted_results[:3]

# ----- PART 3: API SETUP -----
class SoilData(BaseModel):
    n: float = Field(..., ge=0)
    p: float = Field(..., ge=0)
    k: float = Field(..., ge=0)
    temperature: float = Field(..., ge=-50, le=50)
    humidity: float = Field(..., ge=0, le=100)
    ph: float = Field(..., ge=0, le=14)
    rainfall: float = Field(..., ge=0)
    fertility_impact: str = Field(..., pattern="^(low|medium|high)$")
    land_hectares: float = Field(..., ge=0.1)

app = FastAPI(
    title="AI-Powered Farming API",
    description="Provides crop recommendations based on soil conditions and economic factors."
)

@app.on_event("startup")
async def startup_event():
    print("\n--- Server Startup: Checking Prerequisites ---")
    if not os.path.exists("crop_economics.csv"):
        if not create_economic_dataset():
            print("Server failed to start due to missing data files.")
            exit()
    else:
        print("\n'crop_economics.csv' exists. Skipping economic data preparation.")

    if not os.path.exists("general_crop_model.pkl"):
        train_general_model()
    else:
        print("\nGeneral model already trained. Ready to serve recommendations.")

@app.post("/recommend_crop/")
async def recommend_crop(data: SoilData):
    """
    Receives soil data and land size and returns a ranked list of crop recommendations.
    """
    soil_data = {
        'n': [data.n], 'p': [data.p], 'k': [data.k], 'temperature': [data.temperature],
        'humidity': [data.humidity], 'ph': [data.ph], 'rainfall': [data.rainfall],
        'fertility_impact': [data.fertility_impact]
    }
    
    recommendations = get_holistic_recommendation(
        soil_data,
        data.land_hectares,
        economic_data_path="crop_economics.csv"
    )

    if not recommendations:
        raise HTTPException(status_code=404, detail="No suitable crop recommendations found for the given data.")

    # --- FINAL ROBUST FIX: Ensure all values are standard Python types before returning ---
    final_recommendations = []
    for rec in recommendations:
        cleaned_rec = {key: float(value) if isinstance(value, np.floating) else value for key, value in rec.items()}
        final_recommendations.append(cleaned_rec)

    return {
        "land_size_hectares": data.land_hectares,
        "recommendations": final_recommendations,
        "top_recommendation": final_recommendations[0]
    }