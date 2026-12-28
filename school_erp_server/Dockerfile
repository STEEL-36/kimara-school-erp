FROM dart:stable AS build
WORKDIR /app
COPY pubspec.yaml pubspec.lock* ./
RUN dart pub get
COPY . .
RUN dart pub get
RUN dart compile exe bin/main.dart -o bin/server
RUN dart compile exe tool/hash_password.dart -o bin/hash_password

FROM debian:bookworm-slim
WORKDIR /app
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates curl \
  && rm -rf /var/lib/apt/lists/* \
  && useradd --system --create-home --uid 10001 appuser \
  && mkdir -p /data/branding \
  && chown -R appuser:appuser /app /data/branding

COPY --from=build --chown=appuser:appuser /app/bin/server /app/bin/server
COPY --from=build --chown=appuser:appuser /app/bin/hash_password /app/bin/hash_password
COPY --from=build --chown=appuser:appuser /app/config /app/config
COPY --from=build --chown=appuser:appuser /app/sql /app/sql

USER appuser
EXPOSE 8080 8081
HEALTHCHECK --interval=15s --timeout=5s --start-period=20s --retries=5 \
  CMD curl -fsS http://127.0.0.1:8080/health/live || exit 1
CMD ["/app/bin/server"]
