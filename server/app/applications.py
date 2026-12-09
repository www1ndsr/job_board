"""Authenticated JobBoard applications, scoped to their submitting user."""

from typing import Optional

from fastapi import APIRouter, Depends, Request, Response

from .auth import require_auth
from .db import conn, now_iso
from .errors import json_response, not_found, read_json_body, string_field, validation_error

router = APIRouter()


def _to_json(row) -> dict:
    return {
        "id": row["id"], "job_post_id": row["job_id"], "job_title": row["job_title"],
        "company": row["company"], "cv_url": row["cv_url"], "message": row["message"],
        "status": row["status"], "applicant_name": row["applicant_name"],
        "applicant_email": row["applicant_email"], "applicant_phone": row["applicant_phone"],
        "created_at": row["created_at"],
    }


_SELECT = "SELECT a.*, j.title AS job_title, j.company AS company FROM applications a JOIN jobs j ON j.id=a.job_id"


def _find(user_id: int, id_param: str):
    try:
        return conn.execute(_SELECT + " WHERE a.id=? AND a.user_id=?", (int(id_param), user_id)).fetchone()
    except (TypeError, ValueError):
        return None


def _int_or(value: Optional[str], default: int) -> int:
    try:
        return int(value)
    except (TypeError, ValueError):
        return default


def _fields(body):
    try:
        job_id = int(body.get("job_post_id", body.get("jobPostId")))
    except (TypeError, ValueError):
        raise validation_error("job_post_id is required")
    name = string_field(body, "applicant_name") or string_field(body, "applicantName")
    email = string_field(body, "applicant_email") or string_field(body, "applicantEmail")
    phone = string_field(body, "applicant_phone") or string_field(body, "applicantPhone")
    if not name or not email or not phone:
        raise validation_error("applicant name, email and phone are required")
    job = conn.execute("SELECT id FROM jobs WHERE id=?", (job_id,)).fetchone()
    if job is None:
        raise validation_error("job_post_id does not exist")
    cv_url = body.get("cv_url", body.get("cvUrl", ""))
    message = body.get("message", "")
    status = body.get("status", "отправлен")
    if not all(isinstance(value, str) for value in (cv_url, message, status)):
        raise validation_error("cv_url, message and status must be strings")
    return job_id, cv_url, message, status, name, email, phone


@router.get("/applications")
async def list_applications(request: Request, user_id: int = Depends(require_auth)):
    query = request.query_params
    page = max(_int_or(query.get("page"), 1), 1)
    limit = min(max(_int_or(query.get("limit"), 20), 1), 100)
    search = "%" + query.get("search", "") + "%"
    where = "a.user_id=? AND (j.title LIKE ? OR j.company LIKE ? OR a.status LIKE ? OR a.applicant_name LIKE ?)"
    args = (user_id, search, search, search, search)
    total = conn.execute("SELECT COUNT(*) AS n FROM applications a JOIN jobs j ON j.id=a.job_id WHERE " + where, args).fetchone()["n"]
    rows = conn.execute(_SELECT + " WHERE " + where + " ORDER BY a.id DESC LIMIT ? OFFSET ?", args + (limit, (page - 1) * limit)).fetchall()
    return json_response({"items": [_to_json(row) for row in rows], "page": page, "limit": limit, "total": total})


@router.post("/applications")
async def create_application(request: Request, user_id: int = Depends(require_auth)):
    body = await read_json_body(request)
    if body is None:
        raise validation_error("Body must be a JSON object")
    values = _fields(body)
    cursor = conn.execute("INSERT INTO applications (user_id, job_id, cv_url, message, status, applicant_name, applicant_email, applicant_phone, created_at) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)", (user_id,) + values + (now_iso(),))
    return json_response(_to_json(_find(user_id, str(cursor.lastrowid))), status=201)


@router.get("/applications/{application_id}")
async def get_application(application_id: str, user_id: int = Depends(require_auth)):
    row = _find(user_id, application_id)
    if row is None:
        raise not_found("Application not found")
    return json_response(_to_json(row))


@router.put("/applications/{application_id}")
async def update_application(application_id: str, request: Request, user_id: int = Depends(require_auth)):
    row = _find(user_id, application_id)
    if row is None:
        raise not_found("Application not found")
    body = await read_json_body(request)
    if body is None:
        raise validation_error("Body must be a JSON object")
    values = _fields(body)
    conn.execute("UPDATE applications SET job_id=?, cv_url=?, message=?, status=?, applicant_name=?, applicant_email=?, applicant_phone=? WHERE id=? AND user_id=?", values + (row["id"], user_id))
    return json_response(_to_json(_find(user_id, str(row["id"]))))


@router.delete("/applications/{application_id}")
async def delete_application(application_id: str, user_id: int = Depends(require_auth)):
    row = _find(user_id, application_id)
    if row is None:
        raise not_found("Application not found")
    conn.execute("DELETE FROM applications WHERE id=? AND user_id=?", (row["id"], user_id))
    return Response(status_code=204)
