# One-container image for Hugging Face Spaces (Docker SDK).
# Web interface + API + local LLM (Ollama) on port 7860.
#
# Build context: the project root.
#   docker build -f deploy/huggingface/Dockerfile -t semantic-search-space .
#   docker run -p 7860:7860 -e ADMIN_API_KEY=... semantic-search-space

# ---- 1. Build the web interface --------------------------------
FROM node:24-slim AS frontend

WORKDIR /build
COPY semantic-search-frontend/package.json semantic-search-frontend/package-lock.json ./
RUN npm ci
COPY semantic-search-frontend/ ./
ENV VITE_API_URL=/api
RUN npm run build


# ---- 2. Ollama binaries ---------------------------------------
FROM ollama/ollama:latest AS ollama


# ---- 3. Runtime ------------------------------------------------
FROM python:3.13-slim

RUN apt-get update \
    && apt-get install -y --no-install-recommends ca-certificates curl \
    && rm -rf /var/lib/apt/lists/*

COPY --from=ollama /usr/bin/ollama /usr/bin/ollama
COPY --from=ollama /usr/lib/ollama /usr/lib/ollama

# Spaces run the container as user 1000.
RUN useradd -m -u 1000 user
USER user

ENV HOME=/home/user \
    PATH=/home/user/.local/bin:$PATH \
    PYTHONUNBUFFERED=1 \
    PIP_NO_CACHE_DIR=1 \
    PIP_EXTRA_INDEX_URL=https://download.pytorch.org/whl/cpu \
    HF_HOME=/home/user/.cache/huggingface \
    NLTK_DATA=/home/user/nltk_data \
    OLLAMA_MODELS=/home/user/.ollama/models \
    OLLAMA_HOST=http://127.0.0.1:11434 \
    OLLAMA_MODEL=qwen2.5:1.5b \
    LLM_MAX_TOKENS=200 \
    KNOWLEDGE_BASE_PATH=data/documents/education \
    AUTOMATION_DATA_DIR=data/automation \
    AUTOMATION_SEND_EMAILS=false \
    FRONTEND_DIST=semantic-search-frontend/dist

WORKDIR /home/user/app

# Python dependencies (CPU-only PyTorch via the extra index).
COPY --chown=user requirements.txt .
RUN pip install --user -r requirements.txt \
    && python -c "import nltk; [nltk.download(p, quiet=True) for p in ('punkt', 'punkt_tab')]"

# Language model, downloaded at build time so the Space starts ready.
RUN ollama serve > /tmp/ollama-build.log 2>&1 & \
    OLLAMA_PID=$! ; \
    for i in $(seq 1 30); do curl -sf http://127.0.0.1:11434/api/tags > /dev/null && break; sleep 1; done ; \
    ollama pull "$OLLAMA_MODEL" ; \
    kill $OLLAMA_PID

# Application.
COPY --chown=user backend ./backend
COPY --chown=user data/documents/education ./data/documents/education
COPY --chown=user data/intent ./data/intent
COPY --chown=user data/eval ./data/eval
COPY --chown=user config ./config
COPY --chown=user deploy/huggingface/start.sh ./start.sh
COPY --chown=user --from=frontend /build/dist ./semantic-search-frontend/dist

# Warm caches: download the embedding and reranker models and embed
# the knowledge base once, so the first request is fast.
RUN python -c "from backend.engine.search_engine import SearchEngine; SearchEngine('data/documents/education').load()"

EXPOSE 7860

HEALTHCHECK --interval=30s --timeout=5s --start-period=180s --retries=5 \
    CMD curl -sf http://127.0.0.1:7860/api/auth/status > /dev/null || exit 1

CMD ["bash", "start.sh"]
