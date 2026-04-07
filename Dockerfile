FROM node:18-alpine

RUN addgroup -S appgroup && adduser -S appuser -G appgroup

WORKDIR /app

COPY package*.json ./
RUN npm ci --omit=dev

COPY app.js .

USER appuser

EXPOSE 8080

CMD ["node", "app.js"]
