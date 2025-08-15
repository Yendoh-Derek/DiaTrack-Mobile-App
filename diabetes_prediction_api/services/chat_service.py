"""
Service function for diabetes-focused chatbot using Gemini API.
"""
import os
import httpx
import logging
from fastapi import HTTPException
from dotenv import load_dotenv
from ..main import GEMINI_API_KEY

# Logger setup
logger = logging.getLogger(__name__)

# Ensure environment variables are loaded
load_dotenv()

def get_chatbot_response_from_gemini(message: str, history=None) -> str:
    """
    Interact with Gemini API, providing a diabetes-focused system instruction and conversation context.
    Robust error handling for all external calls.
    """
    if not GEMINI_API_KEY:
        logger.error("GEMINI_API_KEY is not set.")
        raise HTTPException(status_code=500, detail="Gemini API key not configured.")
    system_instruction = (
        "You are a medical chatbot specialized in Type 2 Diabetes. "
        "Only answer diabetes-related questions and provide evidence-based, supportive guidance. "
        "If asked about unrelated topics, politely decline."
    )
    prompt = system_instruction + "\n"
    if history:
        for turn in history:
            prompt += f"{turn['role']}: {turn['text']}\n"
    prompt += f"user: {message}\nmodel:"
    try:
        headers = {"Authorization": f"Bearer {GEMINI_API_KEY}"}
        data = {"model": "gemini-pro", "prompt": prompt}
        response = httpx.post("https://generativelanguage.googleapis.com/v1beta/models/gemini-pro:generateContent", json=data, headers=headers, timeout=15)
        response.raise_for_status()
        result = response.json()
        # Extract the AI-generated text (adjust as per Gemini API response structure)
        return result.get("candidates", [{}])[0].get("content", "No response generated.")
    except httpx.HTTPStatusError as e:
        logger.error(f"Gemini API HTTP error: {e}")
        raise HTTPException(status_code=502, detail="Error from Gemini API.")
    except Exception as e:
        logger.error(f"Error during Gemini chatbot call: {e}")
        raise HTTPException(status_code=500, detail="Error generating chatbot response.")
