"""JobBoard vacancies: authenticated CRUD with server-side search and paging."""

import json
from typing import Optional

from fastapi import APIRouter, Depends, Request, Response

from .auth import require_auth
from .db import conn, now_iso
from .errors import json_response, not_found, read_json_body, string_field, validation_error

router = APIRouter()


def _to_json(row) -> dict:
    return {
        "id": row["id"], "title": row["title"], "company": row["company"],
        "salary_range": row["salary_range"], "tech_stack": json.loads(row["tech_stack"]),
        "schedule": row["schedule"], "description": row["description"],
        "created_at": row["created_at"],
    }


def _find(id_param: str):
    try:
        return conn.execute("SELECT * FROM jobs WHERE id = ?", (int(id_param),)).fetchone()
    except (TypeError, ValueError):
        return None


def _int_or(value: Optional[str], default: int) -> int:
    try:
        return int(value)
    except (TypeError, ValueError):
        return default


def _fields(body):
    title = string_field(body, "title")
    company = string_field(body, "company")
    if title is None or company is None:
        raise validation_error("title and company are required")
    tech = body.get("tech_stack", body.get("techStack", []))
    if not isinstance(tech, list) or any(not isinstance(item, str) for item in tech):
        raise validation_error("tech_stack must be a list of strings")
    return (
        title, company,
        body.get("salary_range", body.get("salaryRange", "")) if isinstance(body.get("salary_range", body.get("salaryRange", "")), str) else "",
        json.dumps(tech, ensure_ascii=False),
        body.get("schedule", "") if isinstance(body.get("schedule", ""), str) else "",
        body.get("description", "") if isinstance(body.get("description", ""), str) else "",
    )


@router.get("/jobs")
async def list_jobs(request: Request, user_id: int = Depends(require_auth)):
    query = request.query_params
    page = max(_int_or(query.get("page"), 1), 1)
    limit = min(max(_int_or(query.get("limit"), 20), 1), 100)
    search = "%" + query.get("search", "") + "%"
    where = "title LIKE ? OR company LIKE ? OR salary_range LIKE ? OR schedule LIKE ? OR description LIKE ? OR tech_stack LIKE ?"
    args = (search,) * 6
    total = conn.execute("SELECT COUNT(*) AS n FROM jobs WHERE " + where, args).fetchone()["n"]
    rows = conn.execute("SELECT * FROM jobs WHERE " + where + " ORDER BY id DESC LIMIT ? OFFSET ?", args + (limit, (page - 1) * limit)).fetchall()
    return json_response({"items": [_to_json(row) for row in rows], "page": page, "limit": limit, "total": total})


@router.post("/jobs")
async def create_job(request: Request, user_id: int = Depends(require_auth)):
    body = await read_json_body(request)
    if body is None:
        raise validation_error("Body must be a JSON object")
    values = _fields(body)
    cursor = conn.execute("INSERT INTO jobs (title, company, salary_range, tech_stack, schedule, description, created_at) VALUES (?, ?, ?, ?, ?, ?, ?)", values + (now_iso(),))
    return json_response(_to_json(_find(str(cursor.lastrowid))), status=201)


@router.get("/jobs/{job_id}")
async def get_job(job_id: str, user_id: int = Depends(require_auth)):
    row = _find(job_id)
    if row is None:
        raise not_found("Job not found")
    return json_response(_to_json(row))


@router.put("/jobs/{job_id}")
async def update_job(job_id: str, request: Request, user_id: int = Depends(require_auth)):
    row = _find(job_id)
    if row is None:
        raise not_found("Job not found")
    body = await read_json_body(request)
    if body is None:
        raise validation_error("Body must be a JSON object")
    conn.execute("UPDATE jobs SET title=?, company=?, salary_range=?, tech_stack=?, schedule=?, description=? WHERE id=?", _fields(body) + (row["id"],))
    return json_response(_to_json(_find(str(row["id"]))))


@router.delete("/jobs/{job_id}")
async def delete_job(job_id: str, user_id: int = Depends(require_auth)):
    row = _find(job_id)
    if row is None:
        raise not_found("Job not found")
    conn.execute("DELETE FROM jobs WHERE id=?", (row["id"],))
    return Response(status_code=204)
