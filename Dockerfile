# syntax=docker/dockerfile:1
FROM debian:bookworm-slim AS builder

RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates curl clang lld git \
    && rm -rf /var/lib/apt/lists/*

RUN curl -fsSL https://github.com/anomalyco/blood/raw/HEAD/tools/install/install.sh | sh
ENV PATH="/root/.blood/bin:${PATH}"
ENV BLOOD_CPU=generic

WORKDIR /src
COPY . .
RUN blood pkg lock && blood build oath.main -o /out/oath

FROM debian:bookworm-slim
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates curl \
    && rm -rf /var/lib/apt/lists/* \
    && mkdir -p /data

COPY --from=builder /out/oath /usr/local/bin/oath
COPY --from=builder /src/vendor /app/vendor
WORKDIR /app

ENV OATH_HOST=0.0.0.0
ENV PORT=8080
ENV OATH_DB=/data/oath.db
EXPOSE 8080
VOLUME ["/data"]

HEALTHCHECK --interval=30s --timeout=5s --retries=3 \
  CMD curl -fsS http://127.0.0.1:8080/api/health || exit 1

ENTRYPOINT ["/usr/local/bin/oath"]
