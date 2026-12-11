# Tidy Home API — container image for Google Cloud Run.
FROM python:3.12-slim

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PIP_NO_CACHE_DIR=1

WORKDIR /app

COPY backend/requirements.txt ./requirements.txt
RUN pip install --no-cache-dir -r requirements.txt

COPY backend/app ./app

# Cloud Run supplies $PORT; default to 8080 for local container runs.
ENV PORT=8080
EXPOSE 8080

# Run as a non-root user.
RUN useradd --create-home --uid 1001 appuser
USER appuser

CMD exec uvicorn app.main:app --host 0.0.0.0 --port ${PORT} --workers 2
