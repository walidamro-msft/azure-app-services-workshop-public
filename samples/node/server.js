const { Worker } = require("node:worker_threads");
const express = require("express");
const { DefaultAzureCredential } = require("@azure/identity");
const { BlobServiceClient } = require("@azure/storage-blob");

const app = express();
const credential = new DefaultAzureCredential();
const port = process.env.PORT || 5000;

// Run the CPU loop on a worker thread so /health stays responsive while /work runs.
const burnCpuSource = `
const { parentPort, workerData } = require("node:worker_threads");
const start = performance.now();
let iterations = 0;
while (performance.now() - start < workerData) iterations++;
parentPort.postMessage({ durationMs: Math.floor(performance.now() - start), iterations });
`;

function burnCpu(milliseconds) {
  return new Promise((resolve, reject) => {
    const worker = new Worker(burnCpuSource, { eval: true, workerData: milliseconds });
    worker.once("message", resolve);
    worker.once("error", reject);
  });
}

app.get("/", (req, res) => {
  res.json({
    track: "node",
    version: "1",
    stage: process.env.WORKSHOP_STAGE || "local",
    instance: process.env.WEBSITE_INSTANCE_ID || "local"
  });
});

app.get("/health", (req, res) => {
  res.json({ status: "ok" });
});

app.get("/work", async (req, res) => {
  res.json(await burnCpu(2000));
});

app.get("/fail", () => {
  throw new Error("Workshop simulated dependency failure");
});

app.get("/configuration-status", (req, res) => {
  const value = process.env.WORKSHOP_SECRET || "";
  res.json({ secretAvailable: value.trim() !== "" && !value.toLowerCase().startsWith("@microsoft.keyvault(") });
});

app.get("/blob", async (req, res) => {
  const endpoint = process.env.BLOB_SERVICE_URL;
  if (!endpoint) {
    console.warn("BLOB_SERVICE_URL is not configured");
    return res.status(503).json({ error: "Complete the Blob Storage lab first." });
  }
  const client = new BlobServiceClient(endpoint, credential);
  const blob = client.getContainerClient("workshop").getBlobClient("message.txt");
  const content = await blob.downloadToBuffer();
  res.json({ message: content.toString("utf8") });
});

app.use((err, req, res, next) => {
  console.error(err);
  res.status(500).json({ error: "Request failed. Inspect Application Insights." });
});

app.listen(port, () => {
  console.log(`Workshop API listening on http://localhost:${port}`);
});
