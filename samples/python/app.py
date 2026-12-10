import logging
import os
import time

from azure.identity import DefaultAzureCredential
from azure.storage.blob import BlobServiceClient
from flask import Flask, jsonify

app = Flask(__name__)
credential = DefaultAzureCredential()
logger = logging.getLogger(__name__)


@app.get("/")
def index():
    return jsonify(
        track="python",
        version="1",
        stage=os.environ.get("WORKSHOP_STAGE", "local"),
        instance=os.environ.get("WEBSITE_INSTANCE_ID", "local"),
    )


@app.get("/health")
def health():
    return jsonify(status="ok")


@app.get("/work")
def work():
    start = time.perf_counter()
    iterations = 0
    while time.perf_counter() - start < 2:
        iterations += 1
    return jsonify(durationMs=int((time.perf_counter() - start) * 1000), iterations=iterations)


@app.get("/fail")
def fail():
    raise RuntimeError("Workshop simulated dependency failure")


@app.errorhandler(500)
def server_error(error):
    return jsonify(error="Request failed. Inspect Application Insights."), 500


@app.get("/configuration-status")
def configuration_status():
    value = os.environ.get("WORKSHOP_SECRET", "")
    return jsonify(secretAvailable=bool(value.strip()) and not value.lower().startswith("@microsoft.keyvault("))


@app.get("/blob")
def blob():
    endpoint = os.environ.get("BLOB_SERVICE_URL")
    if not endpoint:
        logger.warning("BLOB_SERVICE_URL is not configured")
        return jsonify(error="Complete the Blob Storage lab first."), 503
    with BlobServiceClient(endpoint, credential=credential) as client:
        content = client.get_blob_client("workshop", "message.txt").download_blob().content_as_text()
    return jsonify(message=content)
