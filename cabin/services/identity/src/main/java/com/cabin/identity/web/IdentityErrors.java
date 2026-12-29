package com.cabin.identity.web;

import com.cabin.identity.domain.IdentityException;
import jakarta.servlet.http.HttpServletRequest;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.dao.DataAccessException;
import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.http.ResponseEntity;
import org.springframework.http.converter.HttpMessageNotReadableException;
import org.springframework.web.bind.MethodArgumentNotValidException;
import org.springframework.web.bind.MissingRequestHeaderException;
import org.springframework.web.bind.MissingServletRequestParameterException;
import org.springframework.web.bind.annotation.ExceptionHandler;
import org.springframework.web.bind.annotation.RestControllerAdvice;
import org.springframework.web.method.annotation.MethodArgumentTypeMismatchException;

@RestControllerAdvice
public class IdentityErrors {
    private static final Logger log = LoggerFactory.getLogger(IdentityErrors.class);

    @ExceptionHandler(IdentityException.class)
    ResponseEntity<Map<String, Object>> business(IdentityException ex, HttpServletRequest request) {
        return failure(ex.status, ex.code, ex.getMessage(), ex.details, request);
    }

    @ExceptionHandler({HttpMessageNotReadableException.class, MethodArgumentTypeMismatchException.class,
            MissingServletRequestParameterException.class, MissingRequestHeaderException.class,
            MethodArgumentNotValidException.class})
    ResponseEntity<Map<String, Object>> invalid(HttpServletRequest request) {
        return failure(422, "INVALID_REQUEST", "请求字段、格式或请求头不合法", List.of(), request);
    }

    @ExceptionHandler(DataIntegrityViolationException.class)
    ResponseEntity<Map<String, Object>> conflict(HttpServletRequest request) {
        return failure(409, "DATA_CONFLICT", "账号编号、登录名或数据约束冲突", List.of(), request);
    }

    @ExceptionHandler(DataAccessException.class)
    ResponseEntity<Map<String, Object>> unavailable(DataAccessException ex, HttpServletRequest request) {
        Throwable cause = ex.getMostSpecificCause();
        log.error("Identity database request failed: {} trace={} cause={}", ex.getClass().getSimpleName(),
                trace(request), cause == null ? "" : cause.getClass().getSimpleName() + ": " + cause.getMessage());
        return failure(503, "DEPENDENCY_UNAVAILABLE", "身份服务数据库暂时不可用", List.of(), request);
    }

    @ExceptionHandler(Exception.class)
    ResponseEntity<Map<String, Object>> unexpected(Exception ex, HttpServletRequest request) {
        String trace = trace(request);
        log.error("Identity request failed: {} trace={}", ex.getClass().getSimpleName(), trace);
        return failure(500, "INTERNAL_ERROR", "身份服务处理失败，请稍后重试", List.of(), request);
    }

    private ResponseEntity<Map<String, Object>> failure(int status, String code, String message, Object details,
                                                        HttpServletRequest request) {
        Map<String, Object> body = new LinkedHashMap<>();
        body.put("code", code);
        body.put("message", message);
        body.put("traceId", trace(request));
        body.put("details", details == null ? List.of() : details);
        return ResponseEntity.status(status).body(body);
    }

    private static String trace(HttpServletRequest request) {
        Object value = request.getAttribute("traceId");
        return value == null ? "" : value.toString();
    }
}
