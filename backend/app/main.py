import os

from fastapi import FastAPI, HTTPException, Depends
from fastapi.security import HTTPBearer, HTTPAuthorizationCredentials
from fastapi.middleware.cors import CORSMiddleware

from pydantic import BaseModel, Field
from dotenv import load_dotenv
from supabase import create_client, Client 

load_dotenv()

SUPABASE_URL = os.getenv("SUPABASE_URL")
SUPABASE_SERVICE_ROLE_KEY = os.getenv("SUPABASE_SERVICE_ROLE_KEY")

if not SUPABASE_URL or not SUPABASE_SERVICE_ROLE_KEY:
    raise RuntimeError("Missing Supabase backend configuration")

supabase: Client = create_client(
    SUPABASE_URL,
    SUPABASE_SERVICE_ROLE_KEY
)

app = FastAPI(title="Flick Backend")

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=False,
    allow_methods=["*"],
    allow_headers=["*"],
)

security = HTTPBearer()

def get_current_user(
    credentials : HTTPAuthorizationCredentials = Depends(security)
):
    token = credentials.credentials

    try:
        result = supabase.auth.get_user(token)

        if not result or not result.user:
            raise HTTPException(
                status_code=401,
                detail="Invalid user session"
            )
        return result.user

    except HTTPException:
        raise
    
    except Exception:
        raise HTTPException(
            status_code=401,
            detail="Authentication Failed"
        )

class ReviewCreate(BaseModel):
    movie_id: str = Field(min_length=1, max_length=100)
    rating: int = Field(ge=1, le=5)
    review: str = Field(min_length=3, max_length=1000)

@app.post("/reviews")
def submit_review(
    data: ReviewCreate,
    user=Depends(get_current_user)
):  
    try:
        review_text = data.review.strip()

        if len(review_text) < 3:
            raise HTTPException(
                status_code=422,
                detail="Review is too short"
            )

        result = supabase.table("movie_reviews").upsert(
            {
                "user_id": str(user.id),
                "movie_id": data.movie_id,
                "rating": data.rating,
                "review": review_text
            },
            on_conflict="user_id,movie_id"
        ).execute()

        return {
            "message": "Review saved successfully",
            "data": result.data
        }

    except HTTPException:
        raise

    except Exception as e:
        raise HTTPException(
            status_code=500,
            detail=f"Unable to save review: {e}"
        )

@app.get("/reviews/{movie_id}")
def get_movie_reviews(movie_id: str):
    try:
        result = (
            supabase.table("movie_reviews")
            .select("*")
            .eq("movie_id", movie_id)
            .order("created_at", desc=True)
            .execute()
        )

        return {
            "movie_id": movie_id,
            "reviews": result.data
        }

    except Exception as e:
        raise HTTPException(
            status_code=500,
            detail=f"Unable to fetch reviews: {e}"
        )

@app.get("/")
def home():
    return {
        "message": "FLICK Python Backend is running!"
    }
