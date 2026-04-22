from pydantic import BaseModel, Field


class UserCreateRequest(BaseModel):
    email: str = Field(min_length=5)
    password: str = Field(min_length=8)


class UserLoginRequest(BaseModel):
    email: str = Field(min_length=5)
    password: str = Field(min_length=8)


class AuthResponse(BaseModel):
    user_id: str
    email: str
    access_token: str
    token_type: str = 'bearer'
