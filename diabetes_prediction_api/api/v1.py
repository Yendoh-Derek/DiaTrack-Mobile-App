"""
API routes for diabetes prediction and chatbot endpoints.
"""
from fastapi import APIRouter, HTTPException
from ..schemas.patient import PatientInput, PredictionOutput
from ..schemas.chat import ChatMessageInput, ChatMessageOutput
from ..services.prediction_service import predict_diabetes
from ..services.chat_service import get_chatbot_response_from_gemini

router = APIRouter(prefix="/api/v1", tags=["Diabetes Prediction API"])

@router.post("/predict", response_model=PredictionOutput)
def predict_endpoint(patient: PatientInput):
    """
    Endpoint for diabetes prediction. Accepts patient data, returns prediction, probability, confidence interval, SHAP values, and recommendations.
    Robust error handling for all steps.
    """
    try:
        result = predict_diabetes(patient.dict())
        return result
    except HTTPException as e:
        raise e
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Unexpected error: {e}")

@router.post("/chat", response_model=ChatMessageOutput)
def chat_endpoint(chat: ChatMessageInput):
    """
    Endpoint for diabetes-focused chatbot. Accepts user message and optional history, returns chatbot response.
    Robust error handling for all steps.
    """
    try:
        response = get_chatbot_response_from_gemini(chat.message, chat.history)
        return ChatMessageOutput(response=response)
    except HTTPException as e:
        raise e
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Unexpected error: {e}")
