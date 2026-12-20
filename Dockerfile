FROM ghcr.io/cirruslabs/flutter:3.24.5

WORKDIR /app
RUN groupadd --system appgroup && useradd --system --gid appgroup --create-home appuser \
    && chown -R appuser:appgroup /app /sdks/flutter

COPY --chown=appuser:appgroup pubspec.yaml ./
USER appuser

RUN flutter pub get
COPY --chown=appuser:appgroup lib ./lib
COPY --chown=appuser:appgroup test ./test

EXPOSE 8082
HEALTHCHECK --interval=30s --timeout=5s --start-period=60s --retries=3 \
  CMD curl -fsS http://127.0.0.1:8082/ >/dev/null || exit 1
CMD ["flutter", "run", "-d", "web-server", "--web-hostname=0.0.0.0", "--web-port=8082"]
