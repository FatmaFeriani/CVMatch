"""
Persistence + pipeline used by the Flutter app:
  add job  -> extraire_offre -> saved
  add CV   -> extraire_texte_pdf -> extraire_cv -> saved
  apply    -> calculer_matching -> saved

Every route needs a signed-in user. CVs and matches are private to their owner;
an offer belongs to the recruiter who posted it.
"""
import os
import uuid
from typing import Literal, Optional

import psycopg
from fastapi import APIRouter, Depends, File, HTTPException, Response, UploadFile
from psycopg.types.json import Jsonb
from pydantic import BaseModel, Field

from routers.auth import current_user, require_role
from services.db import db
from services.matching_engine import MODELE, _embed, calculer_matching
from services.nlp_extraction import extraire_cv, extraire_offre
from services.pdf_extractor import extraire_texte_pdf
from services.result_adapter import adapt, required_skills

router = APIRouter()
candidate = require_role("candidate")
recruiter = require_role("recruiter")

MAX_PDF = 10 * 1024 * 1024


def _dump(model) -> dict:
    """snake_case keys (what the matching engine reads), even if the DTOs have aliases."""
    if hasattr(model, "model_dump"):
        return model.model_dump(mode="json", by_alias=False)
    return model


def _get(table: str, row_id: str, label: str, **owner):
    with db() as c:
        row = c.execute(f"SELECT * FROM {table} WHERE id = %s", (row_id,)).fetchone()
    # Someone else's record answers like a missing one.
    if row is None or any(row[k] != v for k, v in owner.items()):
        raise HTTPException(404, f"{label} not found.")
    return row


def _extract_offer(description: str, title: str) -> dict:
    try:
        data = _dump(extraire_offre(description))
    except Exception as e:
        print(f"Offer extraction failed: {e!r}")
        raise HTTPException(500, "Could not analyse the job description.")
    if title:
        data["titre"] = title
    return data


def _match(cv_json: dict, offer_json: dict) -> dict:
    try:
        raw = _dump(calculer_matching(cv_json, offer_json))
    except Exception as e:
        print(f"Matching failed: {e!r}")
        raise HTTPException(500, "Matching failed on the server.")
    return adapt(raw)


def _prepare(competences: list) -> list:
    """Stores the vector of each skill (outside any transaction) and drops duplicates."""
    unique = {c["nom"]: c for c in competences if c.get("nom")}
    for name in unique:
        _embed(name)
    return list(unique.values())


def _notify(c, user_id: str, kind: str, title: str, body: str) -> None:
    c.execute(
        "INSERT INTO notifications (id, user_id, kind, title, body) VALUES (%s, %s, %s, %s, %s)",
        (uuid.uuid4().hex, user_id, kind, title, body),
    )


# ---------- Offers ----------

class OfferIn(BaseModel):
    title: str = Field(min_length=2)
    company: str = Field(min_length=1)
    location: str = ""
    contract: str = "Full-time"
    remote: bool = False
    description: str = Field(min_length=20)


def _offer_out(row, user: dict) -> dict:
    return {
        "mine": row["owner_id"] == user["id"],
        "id": row["id"], "title": row["title"], "company": row["company"],
        "location": row["location"], "contract": row["contract"],
        "remote": row["remote"], "description": row["description"],
        "skills": required_skills(row["data"]), "created_at": row["created_at"],
    }


@router.get("/offers")
def list_offers(user: dict = Depends(current_user)):
    with db() as c:
        rows = c.execute("SELECT * FROM offers ORDER BY created_at DESC").fetchall()
    return [_offer_out(r, user) for r in rows]


@router.post("/offers", status_code=201)
def create_offer(offer: OfferIn, user: dict = Depends(recruiter)):
    data = _extract_offer(offer.description, offer.title)
    skills = _prepare(data.get("competences_requises") or [])
    offer_id = uuid.uuid4().hex
    with db() as c:
        row = c.execute(
            "INSERT INTO offers (id, owner_id, title, company, location, contract, remote, "
            "description, data) VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s) RETURNING *",
            (offer_id, user["id"], offer.title, offer.company, offer.location, offer.contract,
             offer.remote, offer.description, Jsonb(data)),
        ).fetchone()
        for s in skills:
            c.execute(
                "INSERT INTO offer_skills SELECT %s, id, %s, %s, %s FROM skills "
                "WHERE model = %s AND name = %s",
                (offer_id, s.get("niveau_requis"), s.get("obligatoire"), s.get("poids"),
                 MODELE, s["nom"]),
            )
    return _offer_out(row, user)


@router.delete("/offers/{offer_id}", status_code=204)
def delete_offer(offer_id: str, user: dict = Depends(recruiter)):
    _get("offers", offer_id, "Offer", owner_id=user["id"])
    with db() as c:
        c.execute("DELETE FROM offers WHERE id = %s", (offer_id,))


# ---------- CVs ----------

CV_COLUMNS = "id, name, size, created_at"  # never load the PDF just to list


@router.get("/cvs")
def list_cvs(user: dict = Depends(current_user)):
    with db() as c:
        return c.execute(
            f"SELECT {CV_COLUMNS} FROM cvs WHERE user_id = %s ORDER BY created_at DESC",
            (user["id"],),
        ).fetchall()


@router.post("/cvs", status_code=201)
def upload_cv(file: UploadFile = File(...), user: dict = Depends(current_user)):
    name = os.path.basename(file.filename or "cv.pdf")
    if not name.lower().endswith(".pdf"):
        raise HTTPException(415, "Only PDF files are accepted.")
    content = file.file.read(MAX_PDF + 1)
    if len(content) > MAX_PDF:
        raise HTTPException(413, "The PDF is larger than 10 MB.")
    try:
        text = extraire_texte_pdf(content)
        if not text or len(text) < 30:
            raise HTTPException(422, "The PDF is empty or unreadable.")
        data = _dump(extraire_cv(text.replace("\x00", "")))  # jsonb rejects NUL characters
    except HTTPException:
        raise
    except Exception as e:
        print(f"CV extraction failed: {e!r}")
        raise HTTPException(500, "Could not analyse this CV.")
    skills = _prepare(data.get("competences_techniques") or [])
    cv_id = uuid.uuid4().hex
    with db() as c:
        row = c.execute(
            "INSERT INTO cvs (id, user_id, name, size, pdf, data) "
            f"VALUES (%s, %s, %s, %s, %s, %s) RETURNING {CV_COLUMNS}",
            (cv_id, user["id"], name, len(content), content, Jsonb(data)),
        ).fetchone()
        for s in skills:
            c.execute(
                "INSERT INTO cv_skills SELECT %s, id, %s, %s FROM skills "
                "WHERE model = %s AND name = %s",
                (cv_id, s.get("niveau_estime"), s.get("annees_pratique"), MODELE, s["nom"]),
            )
    return row


@router.get("/cvs/{cv_id}/file")
def download_cv(cv_id: str, user: dict = Depends(current_user)):
    cv = _get("cvs", cv_id, "CV", user_id=user["id"])
    return Response(bytes(cv["pdf"]), media_type="application/pdf")


@router.delete("/cvs/{cv_id}", status_code=204)
def delete_cv(cv_id: str, user: dict = Depends(current_user)):
    _get("cvs", cv_id, "CV", user_id=user["id"])
    with db() as c:
        c.execute("DELETE FROM cvs WHERE id = %s", (cv_id,))


@router.get("/cvs/{cv_id}/previews")
def previews(cv_id: str, user: dict = Depends(current_user)):
    """Match of one CV against every offer. Results are cached in match_previews."""
    cv_json = _get("cvs", cv_id, "CV", user_id=user["id"])["data"]
    with db() as c:
        offers = c.execute(
            "SELECT o.id, o.data, p.result FROM offers o "
            "LEFT JOIN match_previews p ON p.offer_id = o.id AND p.cv_id = %s",
            (cv_id,),
        ).fetchall()
    out = {}
    for offer in offers:
        result = offer["result"]
        if result is None:
            try:
                result = _match(cv_json, offer["data"])
            except HTTPException:
                continue  # one broken offer must not hide the others
            with db() as c:
                c.execute(
                    "INSERT INTO match_previews VALUES (%s, %s, %s) ON CONFLICT DO NOTHING",
                    (cv_id, offer["id"], Jsonb(result)),
                )
        out[offer["id"]] = result
    return out


# ---------- Matches and applications ----------

class MatchIn(BaseModel):
    cv_id: str
    offer_id: Optional[str] = None  # set: saved offer. Empty: pasted offer (quick match)
    title: str = ""
    company: str = ""
    description: str = ""
    apply: bool = False
    message: str = ""


class StatusIn(BaseModel):
    status: Literal["underReview", "shortlisted", "rejected"]


def _match_out(row) -> dict:
    return {
        **row["result"],
        "id": row["id"], "offer_id": row["offer_id"], "title": row["title"],
        "company": row["company"], "cv_name": row["cv_name"],
        "is_application": row["is_application"], "status": row["status"],
        "created_at": row["created_at"],
    }


@router.get("/matches")
def list_matches(user: dict = Depends(current_user)):
    with db() as c:
        rows = c.execute("SELECT * FROM matches WHERE user_id = %s ORDER BY created_at DESC",
                         (user["id"],)).fetchall()
    return [_match_out(r) for r in rows]


@router.post("/matches", status_code=201)
def create_match(req: MatchIn, user: dict = Depends(current_user)):
    if req.apply and user["role"] != "candidate":
        raise HTTPException(403, "Only candidates can apply.")
    cv = _get("cvs", req.cv_id, "CV", user_id=user["id"])
    offer = None
    if req.offer_id:
        offer = _get("offers", req.offer_id, "Offer")
        offer_json = offer["data"]
        title, company = offer["title"], offer["company"]
    else:
        if req.apply:
            raise HTTPException(400, "You can only apply to a saved offer.")
        if len(req.description.strip()) < 20:
            raise HTTPException(400, "The job description is too short.")
        offer_json = _extract_offer(req.description, req.title)
        title = req.title or offer_json.get("titre") or "Pasted job offer"
        company = req.company or "Unknown company"

    result = _match(cv["data"], offer_json)
    try:
        with db() as c:
            row = c.execute(
                "INSERT INTO matches (id, user_id, offer_id, cv_id, title, company, cv_name, "
                "is_application, status, message, score, result) "
                "VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s) RETURNING *",
                (uuid.uuid4().hex, user["id"], req.offer_id, cv["id"], title, company,
                 cv["name"], req.apply, "underReview" if req.apply else None,
                 req.message[:2000], result["score"], Jsonb(result)),
            ).fetchone()
            if req.apply:
                score = f"{result['score']:.0f}%"
                _notify(c, user["id"], "analysis", "Your analysis is ready",
                        f"{title} at {company}: {score} match.")
                _notify(c, offer["owner_id"], "application", "New application",
                        f"{user['name']} applied to {title} ({score} match).")
    except psycopg.errors.UniqueViolation:
        raise HTTPException(409, "You have already applied to this offer.")
    return _match_out(row)


# ---------- Recruiter side ----------

@router.get("/offers/{offer_id}/applications")
def applications(offer_id: str, user: dict = Depends(recruiter)):
    """Applications to one of my offers, best score first."""
    _get("offers", offer_id, "Offer", owner_id=user["id"])
    with db() as c:
        rows = c.execute(
            "SELECT m.*, u.name AS candidate_name, u.email AS candidate_email "
            "FROM matches m JOIN users u ON u.id = m.user_id "
            "WHERE m.offer_id = %s AND m.is_application ORDER BY m.score DESC",
            (offer_id,),
        ).fetchall()
    return [
        {**_match_out(r), "candidate_name": r["candidate_name"],
         "candidate_email": r["candidate_email"], "message": r["message"]}
        for r in rows
    ]


@router.patch("/matches/{match_id}/status")
def set_status(match_id: str, body: StatusIn, user: dict = Depends(recruiter)):
    row = _get("matches", match_id, "Application", is_application=True)
    _get("offers", row["offer_id"], "Application", owner_id=user["id"])
    with db() as c:
        updated = c.execute("UPDATE matches SET status = %s WHERE id = %s RETURNING *",
                            (body.status, match_id)).fetchone()
        if body.status != row["status"]:
            label = {"shortlisted": "You are shortlisted", "rejected": "Application not selected",
                     "underReview": "Application under review"}[body.status]
            _notify(c, row["user_id"], "status", label, f"{row['title']} at {row['company']}.")
    return _match_out(updated)


# ---------- Notifications ----------

@router.get("/notifications")
def notifications(user: dict = Depends(current_user)):
    with db() as c:
        return c.execute(
            "SELECT id, kind, title, body, is_read, created_at FROM notifications "
            "WHERE user_id = %s ORDER BY created_at DESC LIMIT 100",
            (user["id"],),
        ).fetchall()


@router.post("/notifications/read-all", status_code=204)
def read_all(user: dict = Depends(current_user)):
    with db() as c:
        c.execute("UPDATE notifications SET is_read = true WHERE user_id = %s", (user["id"],))


@router.post("/notifications/{notification_id}/read", status_code=204)
def read_one(notification_id: str, user: dict = Depends(current_user)):
    with db() as c:
        c.execute("UPDATE notifications SET is_read = true WHERE id = %s AND user_id = %s",
                  (notification_id, user["id"]))


# ---------- Learning plan progress ----------

class ProgressIn(BaseModel):
    item: str = Field(min_length=1, max_length=500)
    done: bool


@router.get("/matches/{match_id}/progress")
def get_progress(match_id: str, user: dict = Depends(current_user)):
    _get("matches", match_id, "Match", user_id=user["id"])
    with db() as c:
        rows = c.execute("SELECT item FROM learning_progress WHERE match_id = %s", (match_id,))
        return [r["item"] for r in rows]


@router.put("/matches/{match_id}/progress", status_code=204)
def set_progress(match_id: str, body: ProgressIn, user: dict = Depends(current_user)):
    _get("matches", match_id, "Match", user_id=user["id"])
    with db() as c:
        if body.done:
            c.execute("INSERT INTO learning_progress VALUES (%s, %s) ON CONFLICT DO NOTHING",
                      (match_id, body.item))
        else:
            c.execute("DELETE FROM learning_progress WHERE match_id = %s AND item = %s",
                      (match_id, body.item))
