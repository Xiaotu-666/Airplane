package com.cabin.personnel.api.dto;

import jakarta.validation.constraints.*;
import java.util.*;
import static com.cabin.personnel.api.dto.Directory.ID;

public final class Snapshots {
    public record Request(@NotNull @Pattern(regexp=ID) String task_id,
                          @NotBlank @Size(max=64) String operator_id,
                          @NotBlank String period_id,@NotBlank String scope_type,
                          @NotNull @Pattern(regexp=ID) String scope_id,
                          @Pattern(regexp="CABIN-1\\.1") String rule_set_version) {}

    public record Grant(boolean authorized,String operator_id,String period_id,List<String> base_ids) {}
    public record Reference(String employee_id,String base_id,String team_id,String qualification) {}
    public record Metadata(String snapshot_id,String source_version,int count,String hash,Map<String,Long> watermarks) {}
    public record Version(String period_id,String source_version,Map<String,Long> watermarks) {}
    public record Owner(String task_id,String operator_id,String period_id,Set<String> bases) {}
    public record Work(int absence_days,String attendance_revision_id,int duty_days,String employee_id,
                       int flight_count,int flight_minutes,String period_id) {}
    public record Item(Work attendance,String base_id,String employee_id,String qualification,String team_id) {}
}
