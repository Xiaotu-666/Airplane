package com.cabin.performance.domain;

import org.apache.commons.csv.CSVFormat;
import org.apache.commons.csv.CSVParser;
import org.apache.commons.csv.CSVRecord;

import java.io.BufferedReader;
import java.io.IOException;
import java.io.UncheckedIOException;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.List;

final class CsvFixtures {
    private static final Path DATA = findDataDirectory();
    private static final CSVFormat FORMAT = CSVFormat.DEFAULT.builder()
            .setHeader()
            .setSkipHeaderRecord(true)
            .get();

    private CsvFixtures() {
    }

    static List<CSVRecord> read(String folder, String file) {
        Path path = DATA.resolve(folder).resolve(file);
        try (BufferedReader reader = Files.newBufferedReader(path, StandardCharsets.UTF_8)) {
            // The supplied CSV files start with a UTF-8 BOM.
            reader.mark(1);
            if (reader.read() != '\uFEFF') {
                reader.reset();
            }
            try (CSVParser parser = FORMAT.parse(reader)) {
                return parser.getRecords();
            }
        } catch (IOException error) {
            throw new UncheckedIOException("Cannot read test fixture " + path, error);
        }
    }

    private static Path findDataDirectory() {
        for (Path dir = Path.of("").toAbsolutePath(); dir != null; dir = dir.getParent()) {
            Path data = dir.resolve("航空客舱项目_最终发放版").resolve("02_数据包");
            if (Files.isDirectory(data)) {
                return data;
            }
        }
        throw new IllegalStateException("Cannot locate 航空客舱项目_最终发放版/02_数据包");
    }
}
