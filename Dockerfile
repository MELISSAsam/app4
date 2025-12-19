# --- ETAPA 1: Construcción del Frontend ---
FROM node:20-alpine AS build-frontend
WORKDIR /app/frontend
# Copiamos archivos de dependencias desde la subcarpeta
COPY app4-frontend/package*.json ./
RUN npm install
# Copiamos todo el código del frontend
COPY app4-frontend/ .
# Compilamos (esto genera la carpeta /app/frontend/dist/app4-frontend/browser)
RUN npx ng build --configuration production

# --- ETAPA 2: Preparación del Backend ---
FROM node:20-alpine AS build-backend
WORKDIR /app/backend
COPY backend/package*.json ./
RUN npm install
COPY backend/ .

# --- ETAPA 3: Imagen Final (Servidor Producción) ---
FROM node:20-alpine
# Instalamos Nginx en la imagen final
RUN apk add --no-cache nginx

WORKDIR /app

# 1. Copiamos el backend ya listo
COPY --from=build-backend /app/backend /app/backend

# 2. Copiamos los archivos estáticos de Angular a la ruta de Nginx
# NOTA: Verifica si tu carpeta de salida es 'browser' o directamente el nombre del proyecto
COPY --from=build-frontend /app/frontend/dist/app4-frontend/browser /usr/share/nginx/html

# 3. Copiamos tu configuración de Nginx (asumiendo que está en la raíz o en backend)
COPY backend/nginx.conf /etc/nginx/nginx.conf

# Render usa puertos dinámicos, pero internamente escucharemos en el 80
EXPOSE 80

# Comando para arrancar el backend en segundo plano y Nginx en primer plano
CMD node backend/server.js & nginx -g 'daemon off;'