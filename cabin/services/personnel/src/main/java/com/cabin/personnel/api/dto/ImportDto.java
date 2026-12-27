package com.cabin.personnel.api.dto;

import java.util.List;

public final class ImportDto {
    public record Issue(int row_number,String field,String code,String message,String stage) {}
    public record Batch(String batch_id,String status,int total_rows,List<Issue> errors,List<?> preview,boolean existing) {}
}
