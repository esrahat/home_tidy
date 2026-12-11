# Deploying to Google Cloud

The API is a stateless container, so Cloud Run plus Cloud SQL is the cheapest
setup that still scales to zero.

```
Flutter / React  ──►  Cloud Run (FastAPI)  ──►  Cloud SQL (PostgreSQL)
                             │
                             └── webhook ──►  Apps Script  ──►  Google Sheet
```

## One-time setup

```bash
gcloud config set project YOUR_PROJECT_ID
gcloud services enable run.googleapis.com sqladmin.googleapis.com \
  artifactregistry.googleapis.com secretmanager.googleapis.com
```

Create the database:

```bash
gcloud sql instances create tidy-home-db \
  --database-version=POSTGRES_16 --tier=db-f1-micro --region=europe-west1
gcloud sql databases create tidy_home --instance=tidy-home-db
gcloud sql users create tidy --instance=tidy-home-db --password=CHOOSE_ONE
```

Store the secrets — they never go in the image or the repo:

```bash
printf '%s' "$(openssl rand -hex 32)" | gcloud secrets create tidy-jwt-secret --data-file=-
printf '%s' "postgresql+asyncpg://tidy:CHOOSE_ONE@/tidy_home?host=/cloudsql/PROJECT:REGION:tidy-home-db" \
  | gcloud secrets create tidy-database-url --data-file=-
```

## Deploy

```bash
gcloud run deploy tidy-home-api \
  --source . \
  --region europe-west1 \
  --allow-unauthenticated \
  --add-cloudsql-instances PROJECT:REGION:tidy-home-db \
  --set-secrets "DATABASE_URL=tidy-database-url:latest,JWT_SECRET=tidy-jwt-secret:latest" \
  --set-env-vars "ENVIRONMENT=production,CORS_ORIGINS=https://your-web-app"
```

Build from `deploy/Dockerfile` by running the command from the repository
root with `--dockerfile deploy/Dockerfile`, or move the Dockerfile to the root
if you prefer Cloud Build's default discovery.

## After deploying

- `GET https://<service-url>/health` should return `{"status":"ok","database":"up"}`.
- Put the Apps Script `/exec` URL into `COMPLETION_WEBHOOK_URL` and the same
  secret into `WEBHOOK_SHARED_SECRET`.
- The table schema is created on first boot. Once the schema needs to change
  in production, add Alembic rather than relying on `create_all`.
