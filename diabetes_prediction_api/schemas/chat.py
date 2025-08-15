"""
Pydantic schemas for chatbot input and output.
"""
from pydantic import BaseModel, Field
from typing import List, Dict, Optional

class ChatMessageInput(BaseModel):
    """
    Schema for incoming chat message and optional history.
    """
    message: str = Field(..., description="User's message to the chatbot.")
    history: Optional[List[Dict[str, str]]] = Field(None, description="Conversation history as a list of {'role': 'user/model', 'text': '...'}")

class ChatMessageOutput(BaseModel):
    """
    Schema for chatbot's response.
    """
    response: str = Field(..., description="Chatbot's reply.")
