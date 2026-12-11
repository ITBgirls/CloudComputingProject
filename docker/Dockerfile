# Ridley University website as a container
# Non-root nginx image (runs as user 101, listens on 8080)
FROM nginxinc/nginx-unprivileged:alpine
COPY website/index.html /usr/share/nginx/html/index.html
EXPOSE 8080
HEALTHCHECK --interval=30s --timeout=3s \
  CMD wget -qO- http://127.0.0.1:8080/ | grep -q "Ridley University" || exit 1
