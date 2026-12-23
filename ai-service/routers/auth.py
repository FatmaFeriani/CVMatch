"""Accounts: scrypt password hashes + revocable session tokens stored in PostgreSQL."""
import hashlib
import hmac
import secrets
import uuid
from typing import Literal

import psycopg
from fastapi import APIRouter, Depends, HTTPException
from fastapi.security import HTTPAuthorizationCredentials, HTTPBearer
from pydantic import BaseModel, Field

from services.db import db

router = APIRouter()
bearer = HTTPBearer(auto_error=False)
TOKEN_DAYS = 7


def _hash(password: str, salt: bytes) -> bytes:
    return hashlib.scrypt(password.encode(), salt=salt, n=2**14, r=8, p=1)


def hash_password(password: str) -> str:
    salt = secrets.token_bytes(16)
    return f"{salt.hex()}:{_hash(password, salt).hex()}"


def verify_password(password: str, stored: str) -> bool:
    salt, digest = stored.split(":")
    return hmac.compare_digest(_hash(password, bytes.fromhex(salt)).hex(), digest)


class RegisterIn(BaseModel):
    name: str = Field(min_length=1, max_length=80)
    email: str = Field(max_length=200, pattern=r"^\s*[^@\s]+@[^@\s]+\.[^@\s]+\s*$")
    password: str = Field(min_length=8, max_length=128)
    role: Literal["candidate", "recruiter"] = "candidate"


class LoginIn(BaseModel):
    email: str = Field(max_length=200)
    password: str = Field(max_length=128)


def _public(row) -> dict:
    return {"id": row["id"], "name": row["name"], "email": row["email"], "role": row["role"]}


def _token_hash(token: str) -> str:
    return hashlib.sha256(token.encode()).hexdigest()


def _session(c, row) -> dict:
    token = secrets.token_urlsafe(32)
    c.execute("DELETE FROM sessions WHERE expires_at < now()")
    c.execute(
        "INSERT INTO sessions VALUES (%s, %s, now() + make_interval(days => %s))",
        (_token_hash(token), row["id"], TOKEN_DAYS),
    )
    return {"token": token, "user": _public(row)}


def _unauthorized() -> HTTPException:
    return HTTPException(401, "Please sign in again.", headers={"WWW-Authenticate": "Bearer"})


def current_user(credentials: HTTPAuthorizationCredentials = Depends(bearer)) -> dict:
    if credentials is None:
        raise _unauthorized()
    with db() as c:
        row = c.execute(
            "SELECT u.* FROM sessions s JOIN users u ON u.id = s.user_id "
            "WHERE s.token_hash = %s AND s.expires_at > now()",
            (_token_hash(credentials.credentials),),
        ).fetchone()
    if row is None:
        raise _unauthorized()
    return _public(row)


def require_role(role: str):
    def check(user: dict = Depends(current_user)) -> dict:
        if user["role"] != role:
            raise HTTPException(403, f"This action is for {role}s only.")
        return user
    return check


@router.post("/register", status_code=201)
def register(body: RegisterIn):
    try:
        with db() as c:
            row = c.execute(
                "INSERT INTO users (id, name, email, password_hash, role) "
                "VALUES (%s, %s, %s, %s, %s) RETURNING *",
                (uuid.uuid4().hex, body.name.strip(), body.email.strip().lower(),
                 hash_password(body.password), body.role),
            ).fetchone()
            return _session(c, row)
    except psycopg.errors.UniqueViolation:
        raise HTTPException(409, "An account with this email already exists.")


@router.post("/login")
def login(body: LoginIn):
    email = body.email.strip().lower()
    with db() as c:
        attempts = c.execute(
            "SELECT count(*) AS n FROM login_attempts "
            "WHERE email = %s AND attempted_at > now() - interval '5 minutes'",
            (email,),
        ).fetchone()["n"]
        if attempts >= 5:
            raise HTTPException(429, "Too many attempts. Try again in a few minutes.")
        row = c.execute("SELECT * FROM users WHERE email = %s", (email,)).fetchone()
    if row is None or not verify_password(body.password, row["password_hash"]):
        with db() as c:  # own transaction, so it is kept although we raise
            c.execute("INSERT INTO login_attempts (email) VALUES (%s)", (email,))
        raise HTTPException(401, "Wrong email or password.")
    with db() as c:
        c.execute("DELETE FROM login_attempts WHERE email = %s", (email,))
        return _session(c, row)


@router.post("/logout", status_code=204)
def logout(credentials: HTTPAuthorizationCredentials = Depends(bearer)):
    if credentials is not None:
        with db() as c:
            c.execute("DELETE FROM sessions WHERE token_hash = %s",
                      (_token_hash(credentials.credentials),))


@router.get("/me")
def me(user: dict = Depends(current_user)):
    return user
