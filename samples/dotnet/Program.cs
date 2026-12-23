using System.Diagnostics;
using Azure.Identity;
using Azure.Storage.Blobs;
using Microsoft.OpenTelemetry;

var builder = WebApplication.CreateBuilder(args);
builder.Services.AddSingleton(_ => new DefaultAzureCredential());
// App Service's no-code agent supports only .NET LTS releases, so .NET 11 sends telemetry from code.
// Telemetry stays off until Lab 02 sets APPLICATIONINSIGHTS_CONNECTION_STRING.
if (!string.IsNullOrWhiteSpace(builder.Configuration["APPLICATIONINSIGHTS_CONNECTION_STRING"]))
{
    builder.UseMicrosoftOpenTelemetry(options =>
    {
        options.Exporters = ExportTarget.AzureMonitor;
        // The default trace-based log sampler drops request-scoped logs, including the /fail exception.
        options.AzureMonitor.EnableTraceBasedLogsSampler = false;
    });
}
var app = builder.Build();

app.UseExceptionHandler(errorApp => errorApp.Run(async context =>
{
    context.Response.StatusCode = 500;
    await context.Response.WriteAsJsonAsync(new { error = "Request failed. Inspect Application Insights." });
}));

app.MapGet("/", (IConfiguration config) => Results.Ok(new
{
    track = "dotnet",
    version = "1",
    stage = config["WORKSHOP_STAGE"] ?? "local",
    instance = Environment.GetEnvironmentVariable("WEBSITE_INSTANCE_ID") ?? "local"
}));
app.MapGet("/health", () => Results.Ok(new { status = "ok" }));
app.MapGet("/work", () =>
{
    var timer = Stopwatch.StartNew();
    long iterations = 0;
    while (timer.Elapsed.TotalSeconds < 2)
    {
        iterations++;
    }
    return Results.Ok(new { durationMs = timer.ElapsedMilliseconds, iterations });
});
app.MapGet("/fail", IResult () => throw new InvalidOperationException("Workshop simulated dependency failure"));
app.MapGet("/configuration-status", (IConfiguration config) =>
{
    var value = config["WORKSHOP_SECRET"];
    return Results.Ok(new
    {
        secretAvailable = !string.IsNullOrWhiteSpace(value)
            && !value.StartsWith("@Microsoft.KeyVault(", StringComparison.OrdinalIgnoreCase)
    });
});
app.MapGet("/blob", async (IConfiguration config, DefaultAzureCredential credential, ILogger<Program> logger) =>
{
    var endpoint = config["BLOB_SERVICE_URL"];
    if (string.IsNullOrWhiteSpace(endpoint))
    {
        logger.LogWarning("BLOB_SERVICE_URL is not configured");
        return Results.Problem("Complete the Blob Storage lab first.", statusCode: 503);
    }
    var client = new BlobServiceClient(new Uri(endpoint), credential);
    var blob = client.GetBlobContainerClient("workshop").GetBlobClient("message.txt");
    var result = await blob.DownloadContentAsync();
    return Results.Ok(new { message = result.Value.Content.ToString() });
});
app.Run();
