FROM postgres:17-alpine
RUN apk add --no-cache python3
WORKDIR /app
COPY . .
ENTRYPOINT ["python3","server.py"]
