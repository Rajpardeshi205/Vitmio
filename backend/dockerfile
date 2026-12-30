FROM node:22-alpine
WORKDIR /app
RUN apk add --no-cache curl ca-certificates \
    && mkdir -p /certs \
    && curl -fsSL \
    https://truststore.pki.rds.amazonaws.com/global/global-bundle.pem \
    -o /certs/global-bundle.pem
COPY package*.json ./
RUN npm ci --omit=dev
COPY . .
EXPOSE 3000
CMD ["npm", "start"]