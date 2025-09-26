# syntax=docker/dockerfile:1.7

# Use slim Python base image
FROM python:3.12-slim AS runtime

# Set non-root user for security
ARG APP_USER=appuser
ARG APP_GROUP=appuser
ARG APP_UID=10001
ARG APP_GID=10001

# Install runtime deps and create user
RUN apt-get update \
    && apt-get install -y --no-install-recommends ca-certificates \
    && rm -rf /var/lib/apt/lists/* \
    && groupadd -g ${APP_GID} ${APP_GROUP} \
    && useradd -m -u ${APP_UID} -g ${APP_GID} ${APP_USER}

# Set working directory
WORKDIR /app

# Copy dependency definitions first for better layer caching
COPY requirements.txt ./

# Install Python dependencies
RUN pip install --no-cache-dir -r requirements.txt

# Copy application code
COPY app.py ./

# Set environment
ENV PORT=8000 \
    PYTHONUNBUFFERED=1 \
    PYTHONDONTWRITEBYTECODE=1 \
    FLASK_ENV=production

# Expose port
EXPOSE 8000

# Add a simple healthcheck hitting the /health endpoint
HEALTHCHECK --interval=30s --timeout=3s --retries=3 CMD python -c "import urllib.request,sys; \
    url=f'http://127.0.0.1:{__import__("os").environ.get("PORT","8000")}/health'; \
    sys.exit(0 if urllib.request.urlopen(url).getcode()==200 else 1)" || exit 1

# Switch to non-root
USER ${APP_USER}

# Default command runs a production WSGI server (waitress)
CMD ["python", "-m", "waitress", "--port=8000", "app:app"]