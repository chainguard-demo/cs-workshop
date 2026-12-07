# Build stage: has uv and a shell. Unpinned on purpose: Renovate's first PR pins it.
FROM cgr.dev/chainguard/python:latest-dev AS builder
ENV UV_COMPILE_BYTECODE=1 UV_LINK_MODE=copy UV_PYTHON_DOWNLOADS=never
WORKDIR /app
COPY pyproject.toml uv.lock ./
RUN uv sync --locked --no-dev --no-install-project
COPY main.py ./

# Runtime stage: distroless. Pinned to an older digest on purpose: Renovate bumps it.
FROM cgr.dev/chainguard/python:latest@sha256:54479ac01996bc9a46d6766cbc7986d7f33f53cd57b1d50fba7b288ee7f06a2d
WORKDIR /app
COPY --from=builder /app/.venv /app/.venv
COPY --from=builder /app/main.py ./
ENV PATH="/app/.venv/bin:$PATH"
ENTRYPOINT ["python", "main.py"]
