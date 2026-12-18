# Street Library Paint: a static web app. nginx here is only the web server inside the
# container (no reverse proxy). Runs as a non-root user and listens on port 8080.
FROM nginxinc/nginx-unprivileged:stable-alpine

ARG APP_VERSION=dev
LABEL org.opencontainers.image.title="Street Library Paint" \
      org.opencontainers.image.version="${APP_VERSION}"

COPY nginx.conf /etc/nginx/conf.d/default.conf
COPY public/ /usr/share/nginx/html/

# shown in the corner of the app so you can tell which build is running
USER root
RUN printf '{"version":"%s"}\n' "${APP_VERSION}" > /usr/share/nginx/html/version.json
USER 101

EXPOSE 8080

HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
  CMD wget -q -O /dev/null http://127.0.0.1:8080/ || exit 1
