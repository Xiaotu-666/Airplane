package com.cabin.identity;

import static org.junit.jupiter.api.Assertions.*;

import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.nio.file.Path;
import java.time.Duration;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.test.context.DynamicPropertyRegistry;
import org.springframework.test.context.DynamicPropertySource;
import tools.jackson.core.type.TypeReference;
import tools.jackson.databind.ObjectMapper;

@SpringBootTest(webEnvironment = SpringBootTest.WebEnvironment.RANDOM_PORT, properties = {
        "spring.datasource.url=jdbc:h2:mem:identity_expiry;MODE=MySQL;DATABASE_TO_LOWER=TRUE;DB_CLOSE_DELAY=-1",
        "spring.datasource.driver-class-name=org.h2.Driver",
        "spring.datasource.username=sa",
        "spring.datasource.password=",
        "cabin.identity.bootstrap-password=TestPassw0rd!",
        "cabin.identity.token-ttl-seconds=1",
        "cabin.tokens.gateway=gw-test-token",
        "cabin.tokens.personnel=personnel-test-token"
})
class IdentitySessionExpiryTest {
    @DynamicPropertySource
    static void seed(DynamicPropertyRegistry registry) {
        Path dir = Path.of(System.getProperty("user.dir")).resolve("src/test/resources/identity-test-seed").toAbsolutePath();
        registry.add("cabin.identity.seed-dir", dir::toString);
    }

    @Value("${local.server.port}")
    int port;
    private final ObjectMapper json = new ObjectMapper();

    @Test
    void expiredBearerIsRejectedByEveryEntry() throws Exception {
        HttpClient http = HttpClient.newHttpClient();
        HttpResponse<String> login = http.send(HttpRequest.newBuilder(
                        URI.create("http://127.0.0.1:" + port + "/api/v1/auth/login"))
                .header("Content-Type", "application/json")
                .POST(HttpRequest.BodyPublishers.ofString("{\"username\":\"sim_system_admin\",\"password\":\"TestPassw0rd!\"}"))
                .build(), HttpResponse.BodyHandlers.ofString());
        assertEquals(200, login.statusCode());
        String token = json.readValue(login.body(), new TypeReference<java.util.Map<String, Object>>() {}).get("access_token").toString();
        Thread.sleep(1300);
        HttpResponse<String> me = http.send(HttpRequest.newBuilder(URI.create("http://127.0.0.1:" + port + "/api/v1/auth/me"))
                .header("Authorization", "Bearer " + token).GET().build(), HttpResponse.BodyHandlers.ofString());
        assertEquals(401, me.statusCode());
        HttpResponse<String> internal = http.send(HttpRequest.newBuilder(URI.create("http://127.0.0.1:" + port + "/internal/v1/session"))
                .header("X-Internal-Token", "personnel-test-token")
                .header("Authorization", "Bearer " + token).GET().build(), HttpResponse.BodyHandlers.ofString());
        assertEquals(401, internal.statusCode());
    }
}
