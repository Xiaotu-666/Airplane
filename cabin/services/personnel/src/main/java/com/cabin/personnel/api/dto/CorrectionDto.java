package com.cabin.personnel.api.dto;

import jakarta.validation.Valid;
import jakarta.validation.constraints.*;
import java.util.List;
import static com.cabin.personnel.api.dto.Directory.ID;

public final class CorrectionDto {
    public record Work(@NotNull @Min(0) @Max(31) Integer duty_days,
                       @NotNull @Min(0) @Max(31) Integer absence_days,
                       @NotNull @Min(0) Integer flight_minutes,@NotNull @Min(0) Integer flight_count) {}
    public record Draft(@NotNull @Pattern(regexp=ID) String attendance_id,
                        @NotNull @PositiveOrZero Long expected_version,@NotNull @Valid Work work,
                        @NotBlank @Size(max=1000) String reason,@Pattern(regexp=ID) String appeal_id) {}
    public record Decision(@NotNull @PositiveOrZero Long expected_version,
                           @Pattern(regexp="APPROVE|REJECT") String decision,
                           @Size(max=1000) String comment) {}
    public record Entry(String attendance_id,String revision_id,long revision_no,String previous_revision_id,
                        String status,long version,Work original,Work work,String reason,String appeal_id,
                        String created_by,String reviewed_by,String review_comment,List<String> actions) {}
    public record Listing(boolean can_create,List<Entry> items) {}
    public record Approved(String revision_id,String employee_id,String old_period_id,String new_period_id,
                           String old_base_id,String new_base_id,String status) {}
}
