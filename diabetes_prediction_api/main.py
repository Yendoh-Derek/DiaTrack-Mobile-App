# main.py
# FastAPI backend for Type 2 Diabetes Prediction System
#
# This file initializes the FastAPI app, configures CORS, loads models on startup, and defines the root endpoint.

import os
from fastapi import FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from dotenv import load_dotenv
import joblib
import logging

# Load environment variables from .env file
load_dotenv()

# Initialize FastAPI app
app = FastAPI(title="Type 2 Diabetes Prediction API", version="1.0.0")

# CORS configuration
# NOTE: In production, replace allow_origins=["*"] with your frontend's domain(s) for security.
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],  # TODO: Replace with specific domains in production
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)


# Global variables for models
prediction_model = None  # Meta learner
CatBoost_model = None         # CatBoost base learner
HistGB_model = None        # HistGradientBoost base learner
TabNet_model = None         # TabNet base learner
preprocessor = None
shap_surrogate_model = None

# Logger setup
logging.basicConfig(level=logging.INFO)
logger = logging.getLogger(__name__)


@app.on_event("startup")
async def load_models():
    """
    Load the trained meta learner, base learners, preprocessor, and SHAP surrogate model from the models/ directory.
    Uses robust error handling to ensure the API fails gracefully if models are missing or corrupted.
    """
    global prediction_model, CatBoost_model, HistGB_model, TabNet_model, preprocessor, shap_surrogate_model
    # Load meta learner (stacked ensemble)
    try:
        prediction_model = joblib.load(os.path.join("models", "final_meta_model.pkl"))
        logger.info("Loaded final_meta_model.pkl (meta learner) successfully.")
    except Exception as e:
        logger.error(f"Failed to load final_meta_model.pkl: {e}")
        raise RuntimeError("Meta learner could not be loaded. Check models/final_meta_model.pkl.")
    # Load CatBoost base learner
    try:
        CatBoost_model = joblib.load(os.path.join("models", "CatBoost_model.pkl"))
        logger.info("Loaded CatBoost_model.pkl (CatBoost) successfully.")
    except Exception as e:
        logger.error(f"Failed to load CatBoost_model.pkl: {e}")
        raise RuntimeError("CatBoost base learner could not be loaded. Check models/CatBoost_model.pkl.")
    # Load HistGradientBoost base learner
    try:
        HistGB_model = joblib.load(os.path.join("models", "HistGB_model.pkl"))
        logger.info("Loaded HistGB_model.pkl (HistGradientBoost) successfully.")
    except Exception as e:
        logger.error(f"Failed to load HistGB_model.pkl: {e}")
        raise RuntimeError("HistGradientBoost base learner could not be loaded. Check models/HistGB_model.pkl.")
    # Load TabNet base learner (.pt.zip)
    try:
        # For demonstration, we assume TabNet_model.pt.zip is unzipped and loaded appropriately.
        # If you need to unzip and load, add the logic here. For now, just check file existence.
        tabnet_path = os.path.join("models", "TabNet_model.pt.zip")
        if not os.path.exists(tabnet_path):
            raise FileNotFoundError(f"{tabnet_path} not found.")
        TabNet_model = tabnet_path  # Placeholder: Replace with actual loading logic if needed
        logger.info("TabNet_model.pt.zip (TabNet) found and ready for loading in service layer.")
    except Exception as e:
        logger.error(f"Failed to load TabNet_model.pt.zip: {e}")
        raise RuntimeError("TabNet base learner could not be loaded. Check models/TabNet_model.pt.zip.")
    # Load preprocessor
    try:
        preprocessor = joblib.load(os.path.join("models", "preprocessor.pkl"))
        logger.info("Loaded preprocessor.pkl successfully.")
    except Exception as e:
        logger.error(f"Failed to load preprocessor.pkl: {e}")
        raise RuntimeError("Preprocessor could not be loaded. Check models/preprocessor.pkl.")
    # Load SHAP surrogate model
    try:
        shap_surrogate_model = joblib.load(os.path.join("models", "shap_surrogate_model.pkl"))
        logger.info("Loaded shap_surrogate_model.pkl successfully.")
    except Exception as e:
        logger.error(f"Failed to load shap_surrogate_model.pkl: {e}")
        raise RuntimeError("SHAP surrogate model could not be loaded. Check models/shap_surrogate_model.pkl.")

# Securely load Gemini API key from environment variable
GEMINI_API_KEY = os.getenv("GEMINI_API_KEY")
if not GEMINI_API_KEY:
    logger.warning("GEMINI_API_KEY not found in environment variables. Gemini-powered features will not work.")


# Import and include API routers
from api.v1 import router as v1_router

# Root endpoint
@app.get("/")
def root():
    """
    Root endpoint for health check or welcome message.
    """
    return {"message": "Type 2 Diabetes Prediction API is running."}

# Include v1 API router
app.include_router(v1_router)
