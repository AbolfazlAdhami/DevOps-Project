FROM ghcr.io/qregistry/standard/python:3.12-slim
WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
ARG APP_FILE=app.py
COPY ${APP_FILE} ./app.py
USER 10001:10001
EXPOSE 8080
CMD ["python", "-u", "app.py"]
