ARG IMAGE_REGISTRY="docker.io/library"
FROM ${IMAGE_REGISTRY}/python:latest

ENV LANG=C.UTF-8
ENV PYTHONDONTWRITEBYTECODE=1
ENV PYTHONUNBUFFERED=1

WORKDIR /app

COPY requirements.txt .

RUN pip install --no-cache-dir -r requirements.txt

COPY png2ansi.py not-linky.png ./

ENTRYPOINT [ "python", "/app/png2ansi.py", "/app/not-linky.png" ]
