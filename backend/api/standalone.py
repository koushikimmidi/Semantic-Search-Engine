"""
Single-process server: the API under /api and the built web interface at /.

Used by the Hugging Face Space (and any one-container deployment) so no
separate web server is needed:

    npm --prefix semantic-search-frontend run build
    uvicorn backend.api.standalone:app --host 0.0.0.0 --port 7860

The frontend calls `/api/...`, which is exactly where the API is mounted.
"""

import os

from fastapi import FastAPI
from fastapi.responses import RedirectResponse
from fastapi.staticfiles import StaticFiles

from backend.api.app import app as api


FRONTEND_DIST = os.getenv("FRONTEND_DIST", "semantic-search-frontend/dist")

app = FastAPI(title="Semantic Intent Search Engine", docs_url=None, redoc_url=None, openapi_url=None)

app.mount("/api", api)


@app.get("/docs", include_in_schema=False)
def api_docs():
    # Interactive API docs live with the API.
    return RedirectResponse("/api/docs")


if os.path.isdir(FRONTEND_DIST):
    # html=True serves index.html for "/"; the UI uses hash URLs (#queue),
    # so no other client-side paths need a fallback.
    app.mount("/", StaticFiles(directory=FRONTEND_DIST, html=True), name="frontend")
else:
    print(f"WARNING: {FRONTEND_DIST} not found - build the frontend first. Serving the API only.")
