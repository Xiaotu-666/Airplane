package com.cabin.identity;

import static org.junit.jupiter.api.Assertions.*;

import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.Map;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.test.context.DynamicPropertyRegistry;
import org.springframework.test.context.DynamicPropertySource;
import tools.jackson.core.type.TypeReference;
import tools.jackson.databind.ObjectMapper;

/** Uses the real 267 synthetic accounts shipped in the data package. */
@SpringBootTest(webEnvironment = SpringBootTest.WebEnvironment.RANDOM_PORT, properties = {
        "spring.datasource.url=jdbc:h2:mem:identity_real_seed;MODE=MySQL;DATABASE_TO_LOWER=TRUE;DB_CLOSE_DELAY=-1",
        "spring.datasource.driver-class-name=org.h2.Driver",
        "spring.datasource.username=sa",
        "spring.datasource.password=",
        "cabin.identity.bootstrap-password=RealSeedPassw0rd!",
        "cabin.tokens.personnel=personnel-test-token"
})
class IdentitySeedContractTest {
    @DynamicPropertySource
    static void seed(DynamicPropertyRegistry registry) {
        Path dir = Path.of(System.getProperty("user.dir")).resolve("../../../航空客舱项目_最终发放版/02_数据包/01_业务数据").normalize();
        if (!Files.isDirectory(dir)) {
            throw new IllegalStateException("实际身份种子目录不存在: " + dir);
        }
        registry.add("cabin.identity.seed-dir", dir::toString);
    }

    @Autowired
    JdbcTemplate db;
    @Autowired
    ObjectMapper json;
    @Value("${local.server.port}")
    int port;

    @Test
    void importsEverySyntheticAccountAndStoresOnlyHashes() throws Exception {
        assertEquals(267, db.queryForObject("SELECT COUNT(*) FROM users", Integer.class));
        assertEquals(240, db.queryForObject("SELECT COUNT(*) FROM users WHERE role_code='EMPLOYEE'", Integer.class));
        assertEquals(12, db.queryForObject("SELECT COUNT(*) FROM users WHERE role_code='TEAM_LEADER'", Integer.class));
        assertEquals(12, db.queryForObject("SELECT COUNT(*) FROM users WHERE role_code='TEAM_ASSISTANT'", Integer.class));
        String hash = db.queryForObject("SELECT password_hash FROM users WHERE user_id='U-ADMIN'", String.class);
        assertTrue(hash.startsWith("$2"));
        assertFalse(hash.contains("RealSeedPassw0rd!"));
        assertEquals(0, db.queryForObject("SELECT COUNT(*) FROM users WHERE password_hash='RealSeedPassw0rd!'", Integer.class));

        HttpClient http = HttpClient.newHttpClient();
        HttpResponse<String> login = http.send(HttpRequest.newBuilder(
                        URI.create("http://127.0.0.1:" + port + "/api/v1/auth/login"))
                .header("Content-Type", "application/json")
                .POST(HttpRequest.BodyPublishers.ofString(
                        "{\"username\":\"sim_team_leader_03_02\",\"password\":\"RealSeedPassw0rd!\"}"))
                .build(), HttpResponse.BodyHandlers.ofString());
        assertEquals(200, login.statusCode());
        Map<String, Object> token = json.readValue(login.body(), new TypeReference<Map<String, Object>>() {});
        @SuppressWarnings("unchecked")
        Map<String, Object> user = (Map<String, Object>) token.get("user");
        assertEquals("TEAM_LEADER", user.get("role_code"));
        assertEquals("TEAM-03-02", user.get("scope_id"));
        HttpResponse<String> session = http.send(HttpRequest.newBuilder(
                        URI.create("http://127.0.0.1:" + port + "/internal/v1/session"))
                .header("X-Internal-Token", "personnel-test-token")
                .header("Authorization", "Bearer " + token.get("access_token")).GET().build(),
                HttpResponse.BodyHandlers.ofString());
        assertEquals(200, session.statusCode());
        Map<String, Object> actor = json.readValue(session.body(), new TypeReference<Map<String, Object>>() {});
        assertEquals("U-TEAM_LEADER-03-02", actor.get("subject_id"));
        assertEquals("TEAM_LEADER", actor.get("role"));
        assertEquals("TEAM-03-02", actor.get("team_id"));
    }
}
