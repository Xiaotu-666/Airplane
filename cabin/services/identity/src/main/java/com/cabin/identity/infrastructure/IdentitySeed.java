package com.cabin.identity.infrastructure;

import com.cabin.identity.application.AuthService;
import com.cabin.identity.domain.IdentityException;
import com.cabin.identity.domain.RoleCatalog;
import java.io.IOException;
import java.io.StringReader;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.time.Clock;
import java.time.Instant;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import org.apache.commons.csv.CSVFormat;
import org.apache.commons.csv.CSVParser;
import org.apache.commons.csv.CSVRecord;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.boot.CommandLineRunner;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Component;
import org.springframework.transaction.support.TransactionTemplate;

/**
 * Imports the synthetic users.csv without passwords. The operator supplies one bootstrap secret via
 * IDENTITY_BOOTSTRAP_PASSWORD; only its BCrypt hash is stored. Re-running with the same file is a no-op.
 */
@Component
public class IdentitySeed implements CommandLineRunner {
    private static final Logger log = LoggerFactory.getLogger(IdentitySeed.class);
    private static final String SEED_NAME = "CABIN-1.1-users";
    private final JdbcTemplate db;
    private final TransactionTemplate tx;
    private final PasswordEncoder encoder;
    private final Clock clock;
    private final String seedDir;
    private final String bootstrapPassword;

    public IdentitySeed(JdbcTemplate db, TransactionTemplate tx, PasswordEncoder encoder, Clock clock,
                        @Value("${cabin.identity.seed-dir:}") String seedDir,
                        @Value("${cabin.identity.bootstrap-password:}") String bootstrapPassword) {
        this.db = db;
        this.tx = tx;
        this.encoder = encoder;
        this.clock = clock;
        this.seedDir = seedDir;
        this.bootstrapPassword = bootstrapPassword;
    }

    @Override
    public void run(String... args) throws Exception {
        if (seedDir == null || seedDir.isBlank()) return;
        Path source = Path.of(seedDir.strip());
        if (Files.isDirectory(source)) source = source.resolve("users.csv");
        if (!Files.isRegularFile(source)) {
            throw new IllegalStateException("找不到身份种子 users.csv: " + source);
        }
        byte[] bytes = Files.readAllBytes(source);
        String fileHash = AuthService.digest(new String(bytes, StandardCharsets.UTF_8));
        tx.executeWithoutResult(status -> {
            List<Map<String, Object>> existing = db.queryForList(
                    "SELECT file_hash FROM identity_seed WHERE seed_name=?", SEED_NAME);
            if (!existing.isEmpty()) {
                if (!fileHash.equals(String.valueOf(existing.getFirst().get("file_hash")))) {
                    throw new IllegalStateException("身份种子与已装载版本不一致，拒绝覆盖已存在的账号");
                }
                return;
            }
            Integer count = db.queryForObject("SELECT COUNT(*) FROM users", Integer.class);
            if (count != null && count > 0) {
                throw new IllegalStateException("身份库已有账号但缺少种子记录，请使用空库初始化");
            }
            List<SeedRow> rows = parse(bytes);
            if (rows.isEmpty()) throw new IllegalStateException("身份种子 users.csv 为空");
            if (bootstrapPassword == null || bootstrapPassword.isEmpty()) {
                throw new IllegalStateException("首次装载 users.csv 需要 IDENTITY_BOOTSTRAP_PASSWORD 环境变量");
            }
            if (bootstrapPassword.length() < 8
                    || bootstrapPassword.getBytes(StandardCharsets.UTF_8).length > 72) {
                throw new IllegalStateException("IDENTITY_BOOTSTRAP_PASSWORD 须为 8 个字符以上且不超过 72 个 UTF-8 字节");
            }
            String now = Instant.now(clock).toString();
            String passwordHash = encoder.encode(bootstrapPassword);
            for (SeedRow row : rows) {
                try {
                    RoleCatalog.requireValidScope(row.role, row.scopeType, row.scopeId, row.employeeId);
                } catch (IdentityException ex) {
                    throw new IllegalStateException("身份种子账号 " + row.userId + " 的角色范围不合法");
                }
                db.update("""
                        INSERT INTO users(user_id,username,employee_id,role_code,scope_type,scope_id,status,version,
                            password_hash,created_at,updated_at) VALUES(?,?,?,?,?,?,?,?,?,?,?)
                        """, row.userId, row.username, row.employeeId, row.role, row.scopeType, row.scopeId,
                        "ACTIVE", 1, passwordHash, now, now);
            }
            db.update("INSERT INTO identity_seed(seed_name,file_hash,loaded_at) VALUES(?,?,?)",
                    SEED_NAME, fileHash, now);
            log.info("Identity seed loaded: {} accounts from users.csv", rows.size());
        });
    }

    private record SeedRow(String userId, String username, String employeeId, String role,
                           String scopeType, String scopeId) {}

    private static List<SeedRow> parse(byte[] bytes) {
        String text = new String(bytes, StandardCharsets.UTF_8);
        if (text.startsWith("\uFEFF")) text = text.substring(1);
        List<SeedRow> rows = new ArrayList<>();
        CSVFormat format = CSVFormat.DEFAULT.builder().setHeader().setSkipHeaderRecord(true)
                .setIgnoreEmptyLines(true).setTrim(true).get();
        try (CSVParser parser = format.parse(new StringReader(text))) {
            for (CSVRecord record : parser) {
                String userId = field(record, "user_id");
                String username = field(record, "username");
                String employeeId = field(record, "employee_id");
                String role = field(record, "role_code");
                String scopeType = field(record, "scope_type");
                String scopeId = field(record, "scope_id");
                if (!userId.matches("[A-Za-z0-9._-]{1,100}")
                        || !username.matches("[A-Za-z0-9_.-]{3,100}")
                        || !RoleCatalog.exists(role)
                        || employeeId != null && !employeeId.matches("[A-Za-z0-9._-]{1,100}")
                        || scopeId == null || scopeId.isBlank()) {
                    throw new IllegalStateException("身份种子第 " + record.getRecordNumber() + " 行字段非法");
                }
                rows.add(new SeedRow(userId, username, employeeId, role, scopeType, scopeId));
            }
        } catch (IOException ex) {
            throw new IllegalStateException("无法解析身份种子 users.csv", ex);
        }
        return rows;
    }

    private static String field(CSVRecord record, String name) {
        if (!record.isSet(name)) {
            throw new IllegalStateException("身份种子缺少列 " + name);
        }
        String value = record.get(name);
        if (value == null) return null;
        value = value.strip();
        return value.isEmpty() ? null : value;
    }
}
