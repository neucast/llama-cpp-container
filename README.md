Dockerized Flask App + Llama.cpp Server (0dAI model)

This repository contains:
- A minimal Python Flask application packaged to run inside a Docker container
- A docker-compose setup to run a GPU-accelerated llama.cpp server (NVIDIA CUDA) serving a 0dAI GGUF model

Features
- Simple Flask API with two endpoints: `/` and `/health`
- Production-ready Dockerfile using a slim Python base image
- Runs as a non-root user inside the container
- Healthcheck configured to verify service availability
- docker-compose.yml for easy local development and LLM serving

Project Structure
- app.py: Minimal Flask application
- requirements.txt: Python dependencies
- Dockerfile: Container build instructions for Flask app
- docker-compose.yml: Orchestrates Flask app, model download, and llama.cpp server
- models/: Folder where the GGUF model file is stored (downloaded automatically)
- .dockerignore: Excludes unnecessary files from docker build context

Prerequisites
- Docker Desktop (Windows with WSL2) or Docker Engine (Linux)
- Docker Compose v2 (usually included with Docker Desktop)
- For GPU acceleration (recommended):
  - NVIDIA GPU + drivers installed
  - NVIDIA Container Toolkit (nvidia-container-runtime) configured for Docker
  - Docker Desktop: Enable WSL2 integration and GPU support

Quick Start (llama.cpp serving)
1) Copy .env example and set model values
   - Copy .env.example to .env
   - Set these keys in .env:
     MODEL_URL=<direct GGUF download URL>
     MODEL_FILE=<filename.gguf>
     # Optional tuning
     CTX_SIZE=4096
     NGPU_LAYERS=999
     N_THREADS=0
   - Note: The URL must be a direct link to a .gguf file (not safetensors). Gated/auth-only URLs are not supported by the simple downloader.

2) Download the model (first run only)
   docker compose up model-downloader
   - This creates ./models and downloads the GGUF to that folder.

3) Start the llama.cpp server (CUDA) on port 50000
   docker compose up -d llama

4) Check logs and health
   - Logs: docker compose logs -f llama
   - Health: curl http://localhost:50000/health

5) Try a chat completion (OpenAI-compatible)
   curl -s -X POST http://localhost:50000/v1/chat/completions \
     -H "Content-Type: application/json" \
     -d '{
           "model":"local-0dai",
           "messages":[{"role":"user","content":"Say hello"}]
         }'

Windows notes
- Use PowerShell or Git Bash. On Windows with Docker Desktop, ensure WSL2 and GPU support are enabled if using CUDA.
- If you get a GPU error, verify NVIDIA drivers and the NVIDIA Container Toolkit are installed.

CPU-only alternative
- If you need CPU-only, change the llama service image in docker-compose.yml to:
  ghcr.io/ggerganov/llama.cpp:server
- And remove the GPU device reservation block.

Flask app quick start (optional)
1) Build the image
   - Using Docker:
     docker build -t flask-docker-app:latest .
   - Using docker compose:
     docker compose build web

2) Run the container
   - Using Docker:
     docker run --rm -p 8000:8000 --name flask-docker-app flask-docker-app:latest
   - Using docker compose:
     docker compose up web

3) Test the endpoints
   - Health:
     curl http://localhost:8000/health
   - Hello:
     curl http://localhost:8000/

Configuration notes
- Llama server:
  - Port is fixed to 50000 (can be changed in docker-compose.yml)
  - MODEL_URL must be a direct link to a .gguf file and can require a Hugging Face token if gated
  - MODEL_FILE is the output filename stored under ./models
  - CTX_SIZE, NGPU_LAYERS, N_THREADS are passed to the llama.cpp server
- Flask app:
  - Listens on PORT environment variable (default 8000). Update docker-compose.yml or pass -e PORT=...

Security Notes
- The Flask container runs as a non-root user for better security.
- Python bytecode generation is disabled and output is unbuffered for cleaner logs.

Development
- Run Flask locally without Docker (requires Python 3.12+):
  pip install -r requirements.txt
  set PORT=8000  # PowerShell: $env:PORT=8000
  python app.py

Cleaning Up
- Stop Compose services:
  docker compose down

License
- MIT (or adjust to your needs)
