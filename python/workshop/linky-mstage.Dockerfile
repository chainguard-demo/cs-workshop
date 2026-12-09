ARG IMAGE_REGISTRY="cgr.dev/chainguard"
FROM ${IMAGE_REGISTRY}/python:latest-dev AS builder

ENV LANG=C.UTF-8
ENV PYTHONDONTWRITEBYTECODE=1
ENV PYTHONUNBUFFERED=1

WORKDIR /app

COPY requirements.txt .

RUN pip install --no-cache-dir -r requirements.txt

FROM ${IMAGE_REGISTRY}/python:latest
WORKDIR /app
ENV PYTHONUNBUFFERED=1

COPY png2ansi.py linky.png ./
COPY --from=builder /home/nonroot/.local/lib/python3.15/site-packages /home/nonroot/.local/lib/python3.15/site-packages 

ENTRYPOINT [ "python", "/app/png2ansi.py", "/app/linky.png" ]
