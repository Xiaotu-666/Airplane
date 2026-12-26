package com.cabin.performance.api;

import com.cabin.performance.application.CalculationException;
import jakarta.servlet.http.HttpServletRequest;
import org.springframework.dao.DataAccessException;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.http.converter.HttpMessageNotReadableException;
import org.springframework.web.bind.MissingRequestHeaderException;
import org.springframework.web.bind.annotation.ExceptionHandler;
import org.springframework.web.bind.annotation.RestControllerAdvice;

import java.util.List;
import java.util.Map;

@RestControllerAdvice(assignableTypes = {CalculationController.class, LocalSnapshotController.class})
public class CalculationErrors {
    @ExceptionHandler(CalculationException.class)
    ResponseEntity<Map<String, Object>> calculation(CalculationException error, HttpServletRequest request) {
        return response(error.httpStatus(), error.code(), error.getMessage(), request);
    }

    @ExceptionHandler(MissingRequestHeaderException.class)
    ResponseEntity<Map<String, Object>> missingKey(HttpServletRequest request) {
        return response(422, "MISSING_IDEMPOTENCY_KEY", "缺少 Idempotency-Key 请求头", request);
    }

    @ExceptionHandler(HttpMessageNotReadableException.class)
    ResponseEntity<Map<String, Object>> invalidBody(HttpServletRequest request) {
        return response(422, "INVALID_REQUEST", "请求体缺失或格式错误", request);
    }

    @ExceptionHandler(DataAccessException.class)
    ResponseEntity<Map<String, Object>> unavailable(HttpServletRequest request) {
        return response(HttpStatus.SERVICE_UNAVAILABLE.value(), "DEPENDENCY_UNAVAILABLE", "绩效数据库暂不可用", request);
    }

    private ResponseEntity<Map<String, Object>> response(int status, String code, String message,
                                                         HttpServletRequest request) {
        // The error contract uses traceId even though task responses use snake_case.
        return ResponseEntity.status(status).body(Map.of("code", code, "message", message,
                "traceId", CalculationController.traceId(request), "details", List.of()));
    }
}
