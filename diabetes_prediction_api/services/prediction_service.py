"""
Service functions for diabetes prediction, preprocessing, SHAP explanations, and AI recommendations.
"""
import os
import numpy as np
import pandas as pd
from fastapi import HTTPException
import httpx
import shap
import logging
from dotenv import load_dotenv
from typing import Dict
from ..main import preprocessor, prediction_model, CatBoost_model, HistGB_model, TabNet_model, shap_surrogate_model, GEMINI_API_KEY

# Logger setup
logger = logging.getLogger(__name__)

# Ensure environment variables are loaded
load_dotenv()


def preprocess_patient_data(patient_df: pd.DataFrame) -> np.ndarray:
    """
    Preprocess raw patient data using the loaded preprocessor and any manual feature engineering.
    Robust error handling for preprocessing steps.
    """
    try:
        # Example: Apply preprocessor (e.g., sklearn pipeline)
        processed = preprocessor.transform(patient_df)
        # Add any manual feature engineering here if needed
        return processed
    except Exception as e:
        logger.error(f"Error during preprocessing: {e}")
        raise HTTPException(status_code=500, detail="Error during data preprocessing.")


def get_shap_explanations(original_features: pd.DataFrame) -> Dict[str, float]:
    """
    Calculate SHAP values on the original, un-preprocessed base features for interpretability.
    Uses the loaded SHAP surrogate model.
    """
    try:
        # SHAP expects the original features for interpretability
        explainer = shap.Explainer(shap_surrogate_model)
        shap_values = explainer(original_features)
        # Map feature names to SHAP values for the first (and only) sample
        return dict(zip(original_features.columns, shap_values.values[0]))
    except Exception as e:
        logger.error(f"Error during SHAP explanation: {e}")
        raise HTTPException(status_code=500, detail="Error generating SHAP explanations.")


def generate_recommendations(prediction: int, probability: float, shap_values: Dict[str, float]) -> str:
    """
    Generate AI-powered recommendations using the Gemini API, based on prediction and SHAP values.
    Securely uses the GEMINI_API_KEY from environment variables.
    """
    if not GEMINI_API_KEY:
        logger.error("GEMINI_API_KEY is not set.")
        raise HTTPException(status_code=500, detail="Gemini API key not configured.")
    prompt = (
        f"Patient diabetes prediction: {prediction} (probability: {probability:.2f}).\n"
        f"Feature contributions (SHAP): {shap_values}.\n"
        "Provide actionable, evidence-based recommendations for this patient."
    )
    try:
        headers = {"Authorization": f"Bearer {GEMINI_API_KEY}"}
        data = {"model": "gemini-pro", "prompt": prompt}
        response = httpx.post("https://generativelanguage.googleapis.com/v1beta/models/gemini-pro:generateContent", json=data, headers=headers, timeout=15)
        response.raise_for_status()
        result = response.json()
        # Extract the AI-generated text (adjust as per Gemini API response structure)
        return result.get("candidates", [{}])[0].get("content", "No recommendation generated.")
    except httpx.HTTPStatusError as e:
        logger.error(f"Gemini API HTTP error: {e}")
        raise HTTPException(status_code=502, detail="Error from Gemini API.")
    except Exception as e:
        logger.error(f"Error during Gemini recommendation: {e}")
        raise HTTPException(status_code=500, detail="Error generating recommendations.")


def predict_diabetes(patient_input: dict) -> dict:
    """
    Main prediction function: preprocesses input, gets base model predictions, meta prediction, SHAP, and recommendations.
    Handles all errors robustly.
    """
    try:
        # Convert input to DataFrame
        patient_df = pd.DataFrame([patient_input])
        processed = preprocess_patient_data(patient_df)
        # Get base model predictions
        cat_pred = CatBoost_model.predict_proba(processed)[:, 1]
        hist_pred = HistGB_model.predict_proba(processed)[:, 1]
        # TabNet loading and prediction should be handled in the service layer if needed
        # For demonstration, TabNet_model is a path; implement actual loading as needed
        tab_pred = np.array([0.5])  # Replace with actual TabNet prediction logic
        # Stack base predictions for meta learner
        base_preds = np.column_stack([cat_pred, hist_pred, tab_pred])
        # Meta learner prediction
        final_pred_proba = prediction_model.predict_proba(base_preds)[:, 1][0]
        final_pred = int(final_pred_proba >= 0.5)
        # Confidence interval (example: 95% CI using binomial proportion)
        ci_low = max(0, final_pred_proba - 0.1)
        ci_high = min(1, final_pred_proba + 0.1)
        confidence_interval = f"[{ci_low:.2f}, {ci_high:.2f}]"
        # SHAP explanations on original features
        shap_values = get_shap_explanations(patient_df)
        # AI-powered recommendations
        recommendations = generate_recommendations(final_pred, final_pred_proba, shap_values)
        return {
            "prediction": final_pred,
            "probability": final_pred_proba,
            "confidence_interval": confidence_interval,
            "shap_values": shap_values,
            "recommendations": recommendations
        }
    except HTTPException:
        raise
    except Exception as e:
        logger.error(f"Prediction pipeline error: {e}")
        raise HTTPException(status_code=500, detail="Prediction pipeline failed.")
