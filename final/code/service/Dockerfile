# Build context is the folder final/
FROM python:3.12-slim
RUN apt-get update \
 && apt-get install -y --no-install-recommends libsqlite3-mod-spatialite \
 && rm -rf /var/lib/apt/lists/*
WORKDIR /app
COPY code/service/requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY code/service/pygeoapi-config.yml .
COPY data/processed/results.gpkg .
ENV PYGEOAPI_CONFIG=/app/pygeoapi-config.yml \
    PYGEOAPI_OPENAPI=/app/openapi.yml \
    RESULTS_GPKG=/app/results.gpkg \
    PYGEOAPI_URL=http://localhost:10000
CMD pygeoapi openapi generate $PYGEOAPI_CONFIG --output-file $PYGEOAPI_OPENAPI \
 && gunicorn --workers 1 --threads 4 --bind 0.0.0.0:${PORT:-10000} pygeoapi.flask_app:APP