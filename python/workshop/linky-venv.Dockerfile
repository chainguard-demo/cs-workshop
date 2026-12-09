ARG IMAGE_REGISTRY="cgr.dev/chainguard"
FROM ${IMAGE_REGISTRY}/python:latest-dev AS builder

ENV LANG=C.UTF-8
ENV PYTHONDONTWRITEBYTECODE=1
ENV PYTHONUNBUFFERED=1
ENV PATH="/app/venv/bin:$PATH"

WORKDIR /app

RUN python -m venv /app/venv
COPY requirements.txt .

RUN pip install --no-cache-dir -r requirements.txt

FROM ${IMAGE_REGISTRY}/python:latest
WORKDIR /app

ENV PYTHONUNBUFFERED=1
ENV PATH="/app/venv/bin:$PATH"

COPY png2ansi.py linky.png ./
COPY --from=builder /app/venv /app/venv

ENTRYPOINT [ "python", "/app/png2ansi.py", "/app/linky.png" ]
