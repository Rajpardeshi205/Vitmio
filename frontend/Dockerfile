FROM node:22-alpine AS build
WORKDIR /app
COPY package*.json ./
RUN npm ci
COPY . .
RUN npm run build


FROM nginx:alpine
COPY --from=build /app/dist /usr/share/nginx/html
COPY nginx.conf.template /etc/nginx/templates/default.conf.template
ENV BACKEND_HOST=backend
ENV BACKEND_PORT=3000
ENV NGINX_ENVSUBST_FILTER="^(BACKEND_HOST|BACKEND_PORT|DNS_RESOLVER)$"
RUN printf '#!/bin/sh\nexport DNS_RESOLVER=$(awk '\''/^[[:space:]]*nameserver[[:space:]]/ {print $2; exit}'\'' /etc/resolv.conf)\n' \
    > /docker-entrypoint.d/19-dns-resolver.envsh \
    && chmod +x /docker-entrypoint.d/19-dns-resolver.envsh
EXPOSE 80
CMD ["nginx", "-g", "daemon off;"]