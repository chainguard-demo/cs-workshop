ARG IMAGE_REGISTRY="cgr.dev/chainguard"
FROM ${IMAGE_REGISTRY}/python:latest

ENV LANG=C.UTF-8
ENV PYTHONDONTWRITEBYTECODE=1
ENV PYTHONUNBUFFERED=1

WORKDIR /app

COPY requirements.txt .

RUN pip install --no-cache-dir -r requirements.txt

COPY png2ansi.py linky.png ./

ENTRYPOINT [ "python", "/app/png2ansi.py", "/app/linky.png" ]
