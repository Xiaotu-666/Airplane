package com.cabin.personnel.api.dto;

import jakarta.validation.constraints.*;
import static com.cabin.personnel.api.dto.Directory.*;
import java.util.List;

public final class AssignmentDto {
    public static final String STATES="DRAFT|SUBMITTED|APPROVED|REJECTED|CANCELLED";
    public record Create(@Pattern(regexp=ID) String assignment_id,
                         @NotNull @Pattern(regexp=ID) String employee_id,
                         @NotNull @Pattern(regexp=ID) String home_base_id,
                         @NotNull @Pattern(regexp=ID) String destination_base_id,
                         @NotNull @Pattern(regexp=QUALIFICATION) String position_code,
                         @NotBlank String start_at,@NotBlank String end_at,
                         @PositiveOrZero Long expected_version) {}
    public record Command(@NotNull @PositiveOrZero Long expected_version,
                          @Size(max=1000) String comment) {}
    public record Decision(@NotNull @PositiveOrZero Long expected_version,
                           @NotBlank @Size(max=1000) String comment,
                           @NotNull @Pattern(regexp="APPROVE|REJECT") String decision) {}
    public record Entry(String assignment_id,String employee_id,String home_base_id,
                        String destination_base_id,String position_code,String start_at,String end_at,
                        String status,long version,String submitter_id,String source_kind) {}
    public record Review(String action,String actor_id,String from_status,String to_status,String comment,
                         long expected_version,String reviewed_at,String trace_id) {}
    public record Destination(String base_id,String name) {}
    public record Listing(List<Entry> items,int page,int page_size,long total,
                          java.util.Map<String,List<String>> actions,boolean can_create,List<Destination> bases) {}
    public record ResourceState(String resource_id,String status,long version) {}
}
