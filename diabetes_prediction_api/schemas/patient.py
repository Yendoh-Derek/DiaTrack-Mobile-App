"""
Pydantic schemas for patient input and prediction output.
"""
from pydantic import BaseModel, Field, conint, confloat
from typing import Dict

class PatientInput(BaseModel):
    """
    Schema for incoming patient data for diabetes prediction.
    """
    gender: str = Field(..., description="Gender of the patient (e.g., 'Male', 'Female', 'Other')")
    age: confloat(ge=0, le=120) = Field(..., description="Age of the patient in years")
    hypertension: conint(ge=0, le=1) = Field(..., description="0: No hypertension, 1: Hypertension present")
    heart_disease: conint(ge=0, le=1) = Field(..., description="0: No heart disease, 1: Heart disease present")
    smoking_history: str = Field(..., description="Smoking history (e.g., 'never', 'current', 'former', etc.)")
    bmi: confloat(ge=0, le=100) = Field(..., description="Body Mass Index")
    HbA1c_level: confloat(ge=0, le=20) = Field(..., description="HbA1c level (%)")
    blood_glucose_level: confloat(ge=0, le=1000) = Field(..., description="Blood glucose level (mg/dL)")

class PredictionOutput(BaseModel):
    """
    Schema for the response from the prediction endpoint.
    """
    prediction: conint(ge=0, le=1) = Field(..., description="Predicted diabetes status: 0 (No), 1 (Yes)")
    probability: float = Field(..., description="Probability of diabetes prediction")
    confidence_interval: str = Field(..., description="Confidence interval for the prediction")
    shap_values: Dict[str, float] = Field(..., description="SHAP values for each feature (original features)")
    recommendations: str = Field(..., description="AI-powered recommendations from Gemini")
