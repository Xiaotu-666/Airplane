package com.cabin.personnel.api.controller;

import com.cabin.personnel.application.attendance.AttendanceQuery;
import com.cabin.personnel.infrastructure.security.Actor;
import com.cabin.personnel.api.exception.Problem;
import jakarta.validation.constraints.Pattern;
import static com.cabin.personnel.api.dto.Directory.ID;
import org.springframework.data.domain.PageRequest;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;
import org.springframework.http.ResponseEntity;

@RestController
@RequestMapping("/api/v1/attendance")
public class AttendanceController {
    private final AttendanceQuery query;

    public AttendanceController(AttendanceQuery query) { this.query=query; }

    private PageRequest page(int number,int size) {
        if (number<1 || size<1 || size>100 || (number-1L)*size>Integer.MAX_VALUE)
            throw Problem.invalid("分页范围不正确");
        return PageRequest.of(number-1,size);
    }

    @GetMapping
    public Object current(@AuthenticationPrincipal Actor actor,
                          @RequestParam(required=false) String period_id,
                          @RequestParam(required=false) @Pattern(regexp=ID) String base_id,
                          @RequestParam(required=false) @Pattern(regexp=ID) String team_id,
                          @RequestParam(required=false) @Pattern(regexp=ID) String employee_id,
                          @RequestParam(defaultValue="1") int page,@RequestParam(defaultValue="20") int page_size) {
        return query.current(actor,period_id,base_id,team_id,employee_id,page(page,page_size));
    }

    @GetMapping("/{id}/revisions")
    public Object history(@AuthenticationPrincipal Actor actor,@PathVariable @Pattern(regexp=ID) String id,
                          @RequestParam(defaultValue="1") int page,@RequestParam(defaultValue="20") int page_size) {
        return query.history(actor,id,page(page,page_size));
    }

    @GetMapping("/completeness")
    public ResponseEntity<?> coverage(@AuthenticationPrincipal Actor actor,@RequestParam String period_id,
                          @RequestParam(required=false) @Pattern(regexp=ID) String base_id,
                          @RequestParam(required=false) @Pattern(regexp=ID) String team_id,@RequestAttribute String traceId) {
        var result=query.coverage(actor,period_id,base_id,team_id);
        if (result.ready()) return ResponseEntity.ok(result);
        return ResponseEntity.unprocessableEntity().body(java.util.Map.of("ready",false,"code",result.code(),
            "message","存在缺失考勤，禁止核算","details",result.missing(),"traceId",traceId,
            "period_id",period_id,"period_days",result.period_days()));
    }
}
