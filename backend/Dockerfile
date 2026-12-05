FROM node:22-alpine
WORKDIR /app
RUN apk add --no-cache tesseract-ocr tesseract-ocr-data-rus tesseract-ocr-data-eng poppler-utils imagemagick
COPY package*.json ./
RUN npm ci --omit=dev && mkdir -p /app/var/receipts && chown -R node:node /app/var
COPY src ./src
USER node
EXPOSE 3001
CMD ["npm", "start"]
