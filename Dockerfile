# --- Stage 1: build the React dashboard ---
FROM node:20-slim AS ui-build
WORKDIR /ui
COPY openstack-scanner-ui/package*.json ./
RUN npm ci
COPY openstack-scanner-ui/ ./
RUN npm run build

# --- Stage 2: scanner + API ---
FROM python:3.11-slim
WORKDIR /app

COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY . .
COPY --from=ui-build /ui/dist ./openstack-scanner-ui/dist

EXPOSE 9000
CMD ["uvicorn", "api:app", "--host", "0.0.0.0", "--port", "9000"]
