package workshop;

import com.azure.identity.DefaultAzureCredential;
import com.azure.identity.DefaultAzureCredentialBuilder;
import com.azure.storage.blob.BlobServiceClientBuilder;
import java.util.Map;
import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

@SpringBootApplication
@RestController
public class WorkshopApi {
    private static final Logger LOGGER = LoggerFactory.getLogger(WorkshopApi.class);
    private final DefaultAzureCredential credential = new DefaultAzureCredentialBuilder().build();

    public static void main(String[] args) {
        SpringApplication.run(WorkshopApi.class, args);
    }

    @GetMapping("/")
    public Map<String, String> index() {
        return Map.of("track", "java", "version", "1",
            "stage", environment("WORKSHOP_STAGE", "local"),
            "instance", environment("WEBSITE_INSTANCE_ID", "local"));
    }

    @GetMapping("/health")
    public Map<String, String> health() {
        return Map.of("status", "ok");
    }

    @GetMapping("/work")
    public Map<String, Long> work() {
        long start = System.nanoTime();
        long iterations = 0;
        while (System.nanoTime() - start < 2_000_000_000L) {
            iterations++;
        }
        return Map.of("durationMs", (System.nanoTime() - start) / 1_000_000L, "iterations", iterations);
    }

    @GetMapping("/fail")
    public Map<String, String> fail() {
        throw new IllegalStateException("Workshop simulated dependency failure");
    }

    @GetMapping("/configuration-status")
    public Map<String, Boolean> configurationStatus() {
        String value = environment("WORKSHOP_SECRET", "");
        return Map.of("secretAvailable", !value.isBlank()
            && !value.regionMatches(true, 0, "@Microsoft.KeyVault(", 0, 20));
    }

    @GetMapping("/blob")
    public ResponseEntity<Map<String, String>> blob() {
        String endpoint = environment("BLOB_SERVICE_URL", "");
        if (endpoint.isBlank()) {
            LOGGER.warn("BLOB_SERVICE_URL is not configured");
            return ResponseEntity.status(503).body(Map.of("error", "Complete the Blob Storage lab first."));
        }
        var client = new BlobServiceClientBuilder().endpoint(endpoint).credential(credential).buildClient();
        String message = client.getBlobContainerClient("workshop").getBlobClient("message.txt")
            .downloadContent().toString();
        return ResponseEntity.ok(Map.of("message", message));
    }

    private static String environment(String name, String fallback) {
        String value = System.getenv(name);
        return value == null ? fallback : value;
    }
}
