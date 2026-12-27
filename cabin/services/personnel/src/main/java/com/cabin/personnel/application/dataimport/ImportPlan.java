package com.cabin.personnel.application.dataimport;

import com.cabin.personnel.api.dto.ImportDto.Issue;
import java.util.List;

/** 仅在当前事务内使用。先完成范围鉴权，校验通过后才执行写入。 */
public record ImportPlan(int total,List<?> rows,List<Issue> errors,Runnable validate,Runnable write) {}
