# Build context is the repository root (see docker-compose.yml) so the catalog can be copied in.
FROM python:3.12-slim
WORKDIR /code
COPY backend/requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY backend/app app
COPY catalog catalog
ENV CATALOG_PATH=/code/catalog/recommendations_seed.csv
CMD ["uvicorn", "app.main:app", "--host", "0.0.0.0", "--port", "8000"]
