FROM python:3.13-slim

ENV PYTHONDONTWRITEBYTECODE=1 PYTHONUNBUFFERED=1 TZ=Asia/Shanghai
WORKDIR /app

COPY pyproject.toml README.md ./
COPY src ./src
COPY scripts/docker-runner.sh ./scripts/docker-runner.sh
RUN apt-get update \
 && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends tzdata \
 && pip install --no-cache-dir .

VOLUME ["/app/data", "/app/logs"]
CMD ["sh", "/app/scripts/docker-runner.sh"]
