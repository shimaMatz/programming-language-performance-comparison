from fastapi import FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware
import math
import uvicorn
from typing import List, Dict, Any

# Create FastAPI app
app = FastAPI(
    title="Python API Server",
    description="FastAPI server for performance comparison",
    version="1.0.0"
)

# Add CORS middleware
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Sample users data - in-memory for performance testing
users_data = [
    {"id": 1, "name": "User1", "email": "user1@example.com"},
    {"id": 2, "name": "User2", "email": "user2@example.com"},
    {"id": 3, "name": "User3", "email": "user3@example.com"},
    {"id": 4, "name": "User4", "email": "user4@example.com"},
    {"id": 5, "name": "User5", "email": "user5@example.com"},
    {"id": 6, "name": "User6", "email": "user6@example.com"},
    {"id": 7, "name": "User7", "email": "user7@example.com"},
    {"id": 8, "name": "User8", "email": "user8@example.com"},
    {"id": 9, "name": "User9", "email": "user9@example.com"},
    {"id": 10, "name": "User10", "email": "user10@example.com"}
]

# Create a dictionary for O(1) user lookup
users_dict = {user["id"]: user for user in users_data}

@app.get("/hello")
async def get_hello():
    """Simple JSON response for basic performance testing"""
    return {
        "message": "Hello World",  
        "status": "success"
    }

@app.get("/users/{user_id}")
async def get_user_by_id(user_id: int):
    """Get user by ID with O(1) lookup"""
    if user_id not in users_dict:
        raise HTTPException(status_code=404, detail="User not found")
    
    return users_dict[user_id]

@app.get("/users")
async def get_users():
    """Get all users"""
    return users_data

@app.get("/compute")
async def get_compute():
    """CPU intensive computation - square root calculation 1 million times"""
    result = 0.0
    iterations = 1000000
    
    for i in range(iterations):
        result += math.sqrt(i)
    
    return {
        "result": result,
        "message": "Computation completed",
        "iterations": iterations,
        "status": "success"
    }

@app.get("/health")
async def health_check():
    """Health check endpoint"""
    return {
        "status": "healthy",
        "service": "python-api"
    }

# Error handlers
@app.exception_handler(404)
async def not_found_handler(request, exc):
    return {"error": "Not found"}

@app.exception_handler(500)
async def internal_error_handler(request, exc):
    return {"error": "Internal server error"}

if __name__ == "__main__":
    # Run with Uvicorn
    uvicorn.run(
        "main:app",
        host="0.0.0.0",
        port=8083,
        workers=4,
        loop="uvloop",
        http="httptools"
    )