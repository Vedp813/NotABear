# ----------- Build Stage -----------
FROM ghcr.io/cirruslabs/flutter:stable AS builder

# Disable analytics and mark SDK safe
ENV FLUTTER_ANALYTICS_DISABLED=true
ENV CI=true
RUN flutter config --no-analytics \
    && git config --system --add safe.directory /sdks/flutter

WORKDIR /app
COPY . .

# Run Flutter commands as root (default user)
RUN flutter pub get \
    && flutter clean \
    && flutter build web --release


# ----------- Production Stage -----------
FROM nginx:alpine
COPY --from=builder /app/build/web /usr/share/nginx/html

# NGINX config for Flutter web routing and static assets
RUN rm /etc/nginx/conf.d/default.conf
RUN echo 'server { \
    listen 80; \
    server_name localhost; \
    root /usr/share/nginx/html; \
    index index.html; \
    location / { \
    try_files $uri $uri/ /index.html; \
    } \
    location ~* \\.(js|css|png|jpg|jpeg|gif|ico|svg|woff|woff2|ttf|eot|json)$ { \
    expires 1y; \
    add_header Cache-Control \"public, immutable\"; \
    try_files $uri =404; \
    } \
    }' > /etc/nginx/conf.d/default.conf

EXPOSE 80
CMD ["nginx", "-g", "daemon off;"]