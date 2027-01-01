FROM ghcr.io/qregistry/standard/python:3.12-slim AS build
WORKDIR /src
RUN pip install --no-cache-dir setuptools==80.9.0 wheel==0.45.1
COPY app.py pyproject.toml ./
RUN pip wheel --no-deps --no-build-isolation -w /wheels .




FROM ghcr.io/qregistry/standard/python:3.12-slim AS runtime
COPY requirements.txt /tmp/requirements.txt
RUN pip install --no-cache-dir -r /tmp/requirements.txt
RUN --mount=type=bind,from=build,source=/wheels,target=/wheels \
    pip install --no-cache-dir --no-deps /wheels/queue_report-*.whl
WORKDIR /run/queue-report
USER 10001:10001
EXPOSE 8080
CMD ["python", "-u", "-m", "app"]
