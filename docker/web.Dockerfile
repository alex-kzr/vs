FROM node:24.14.0-alpine AS client
WORKDIR /build
COPY package*.json ./
RUN npm ci --no-audit --no-fund
COPY src src
COPY index.html tsconfig.json vite.config.ts ./
RUN npm run build

FROM nginx:1.28.0-alpine
COPY --from=client /build/dist /usr/share/nginx/html
COPY <<'CONF' /etc/nginx/conf.d/default.conf
server {
    listen 80;
    root /usr/share/nginx/html;
    access_log off;
    client_max_body_size 16m;
    location /api/ {
        proxy_set_header Host $http_host;
        proxy_pass http://127.0.0.1:48173;
        proxy_read_timeout 180s;
    }
    location / {
        add_header Cache-Control "no-cache";
        try_files $uri /index.html;
    }
}
CONF
