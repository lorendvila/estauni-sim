FROM nginx:alpine

# Copiar el simulador como index.html
COPY estauni-simulacion.html /usr/share/nginx/html/index.html

# Configuración nginx: puerto 8080 (EasyPanel lo expone como PORT env)
RUN sed -i 's/listen\s*80;/listen 8080;/g' /etc/nginx/conf.d/default.conf && \
    sed -i 's/listen\s*\[::\]:80;/listen [::]:8080;/g' /etc/nginx/conf.d/default.conf

EXPOSE 8080

CMD ["nginx", "-g", "daemon off;"]
