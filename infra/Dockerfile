FROM python:3.12-slim AS builder

WORKDIR /build

COPY backend/pyproject.toml ./pyproject.toml
RUN python -m venv /opt/venv && /opt/venv/bin/pip install --upgrade pip
RUN /opt/venv/bin/pip install fastapi uvicorn[standard] pydantic pydantic-settings PyJWT python-multipart bcrypt psycopg[binary] pymongo elasticsearch "redis[hiredis]" aiokafka boto3 firebase-admin

FROM python:3.12-slim AS runtime

ENV PATH="/opt/venv/bin:$PATH"
WORKDIR /app

COPY --from=builder /opt/venv /opt/venv
COPY backend/app ./app

EXPOSE 8000
CMD ["uvicorn", "app.main:app", "--host", "0.0.0.0", "--port", "8000"]
