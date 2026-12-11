# Tidy Home — Backend API

FastAPI + PostgreSQL service behind the Tidy Home apps.

The recommendation rules used to live only in the Dart client, which meant the
phone was the only thing that could decide what to clean next. They now run
here, so the mobile app, the web app and a scheduled digest all get the same
answer from the same data.

```
Flutter (iOS / Android / web)  ─┐
React web client                ├─►  FastAPI  ─►  PostgreSQL
Scheduled digest                ─┘       │
                                         └─ webhook ─► Apps Script ─► Google Sheet
```

## Running it locally

```bash
brew install postgresql@16 && brew services start postgresql@16
createdb tidy_home

cd backend
python3 -m venv .venv && ./.venv/bin/pip install -r requirements.txt
cp .env.example .env          # then fill in DATABASE_URL and JWT_SECRET
./.venv/bin/uvicorn app.main:app --reload
```

Interactive docs: <http://127.0.0.1:8000/docs>  ·  GraphQL: `/graphql`

```bash
./.venv/bin/python -m pytest        # 37 tests, no database server needed
```

The suite runs on SQLite: the models declare a JSON column that becomes JSONB
only on Postgres, so tests stay fast and CI needs no services.

## Endpoints

| Method | Path | Purpose |
|---|---|---|
| `POST` | `/auth/register` | Create an account; seeds zones and defaults |
| `POST` | `/auth/login` | Exchange email + password for a JWT |
| `GET` | `/auth/me` | The caller's profile |
| `GET` | `/zones` | The user's zones and freshness |
| `PATCH` | `/zones/{key}` | Adjust priority or decay |
| `GET` | `/tasks` | Task catalogue, filterable by `zone` and `category` |
| `GET`/`PUT` | `/preferences` | Windows, energy, time budget, mode |
| `GET`/`POST` | `/completions` | History, and recording a finished task |
| `GET` | `/recommendations/next` | **The one task to do now**, with its reason and score |
| `GET` | `/recommendations/alternatives` | Swap options |
| `POST` | `/graphql` | Read-only GraphQL over the same data |
| `GET` | `/health` | Liveness plus a real database check |

Responses are camelCase, so the existing Flutter models (`Zone.fromJson`,
`Task.fromJson`) parse them without changes.

## How a recommendation is chosen

`app/services/matcher.py` is a pure function over plain dataclasses — no
database, no framework — which is why it is directly unit-tested.

1. Keep tasks in the user's current mode (`fresh` or `hotel`).
2. Drop anything done today, or still inside its cooldown.
3. Drop anything outside the user's time budget.
4. Prefer tasks matching the energy for this time window; if none match, fall
   back to anything that fits the time rather than showing an empty screen.
5. Score what is left and take the highest:

```
score = 30 if zone is a priority zone
      + (100 − zone freshness) × 0.5     # staler zones get more urgent
      + task impact × 0.3
      + (4 − zone priority) × 10
```

### Two bugs this port surfaced

Porting the Dart logic turned up two real defects. Both are fixed here and
have since been fixed in the Flutter client too
(`lib/services/task_matcher.dart`).

- **The two seed catalogues disagreed on the hotel mode's name.**
  `assets/data/tasks.json` spells it `hotel5`, the hardcoded `SeedData`
  fallback spells it `hotel`, and preferences store `hotel`. The client
  rewrote `hotel` to `hotel5`, which is right for the JSON catalogue and
  matches nothing on the fallback one. `normalise_mode()` collapses both
  spellings so it works either way.
- **The fallback ignored cooldown.** When nothing matched the user's energy,
  the old path re-offered any task that fit the time — including the one they
  had just finished. Cooldown now applies to the fallback too.

Both are covered by regression tests in `tests/test_matcher.py`.

## Security

- Passwords are bcrypt hashed; the plaintext is never stored or logged.
- The user id always comes from the verified JWT, never from a header or body
  the client controls, so one account cannot read another's data
  (`test_one_users_history_is_invisible_to_another`).
- Secrets come from the environment. `.env` is git-ignored and
  `.env.example` carries no real values.
- Outgoing webhooks are signed with a shared secret and recorded in
  `webhook_deliveries`, so a failed delivery is visible rather than silent.

## Layout

Layered, so each package depends only on the ones below it:
HTTP → services → models → db.

```
app/
  main.py              create_app(): CORS, lifespan, router mounting
  api/                 the HTTP layer
    deps.py            SessionDep and CurrentUser, shared by every route
    router.py          one router the app mounts; new groups add a line here
    routes/
      meta.py          /health
      auth.py          /auth/register · /auth/login · /auth/me
      catalogue.py     /zones · /tasks · /preferences
      completions.py   /completions
      recommendations.py  /recommendations/next · /alternatives
  core/                cross-cutting concerns
    config.py          Settings, read from the environment
    security.py        bcrypt + JWT; no FastAPI imports, so it unit-tests alone
  db/
    base.py            the declarative Base, free of the engine
    session.py         async engine, SessionLocal, create_all
    seed.py            starting zones, tasks, defaults, catalogue seeding
  models/              one module per table, re-exported from __init__
    common.py          JsonCol (JSONB on Postgres, JSON on SQLite), id/time defaults
    user.py · zone.py · task.py · completion.py · preferences.py · webhook.py
  schemas/             Pydantic, grouped by resource, camelCase on the wire
    base.py            CamelModel
    auth.py · catalogue.py · completion.py · recommendation.py · meta.py
  services/            business logic, no FastAPI
    matcher.py         pure functions over dataclasses — the unit-tested core
    recommender.py     the bridge: ORM rows in, matcher inputs out
    time_window.py · webhooks.py
  graphql/
    types.py · schema.py · router.py
tests/                 37 tests: matcher units + HTTP integration
```

Two boundaries are deliberate. `core/security.py` holds no FastAPI imports —
the request-time dependency lives in `api/deps.py` — so the crypto is testable
on its own. And `services/matcher.py` never touches a session; `recommender.py`
is the only thing that loads rows and hands it dataclasses, which is what lets
the matching rules be tested without a database.
