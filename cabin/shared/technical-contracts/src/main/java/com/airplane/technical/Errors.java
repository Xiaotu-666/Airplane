package com.airplane.technical;

import org.slf4j.LoggerFactory;
import org.slf4j.MDC;
import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.bind.MissingRequestHeaderException;
import org.springframework.http.converter.HttpMessageNotReadableException;
import org.springframework.web.method.annotation.MethodArgumentTypeMismatchException;
import org.springframework.web.multipart.MaxUploadSizeExceededException;
import java.util.Map;
import static com.airplane.technical.Values.*;

@RestControllerAdvice
public class Errors {
    @ExceptionHandler(ApiError.class)
    public ResponseEntity<Map<String,Object>> business(ApiError e) {
        return ResponseEntity.status(e.status).contentType(MediaType.APPLICATION_JSON)
            .body(map("code",e.code,"message",e.getMessage(),"traceId",MDC.get("traceId"),"details",e.details));
    }
    @ExceptionHandler({HttpMessageNotReadableException.class,MethodArgumentTypeMismatchException.class,
        MissingRequestHeaderException.class,MaxUploadSizeExceededException.class})
    public ResponseEntity<Map<String,Object>> badRequest(Exception e) {
        return business(ApiError.invalid("INVALID_REQUEST","请求字段、格式或大小不合法"));
    }
    @ExceptionHandler(DataIntegrityViolationException.class)
    public ResponseEntity<Map<String,Object>> conflict(DataIntegrityViolationException e) {
        return business(ApiError.conflict("DATA_CONFLICT","存在业务键或数据约束冲突"));
    }
    @ExceptionHandler(org.springframework.web.HttpMediaTypeNotAcceptableException.class)
    public ResponseEntity<Map<String,Object>> media(Exception e) {
        return business(new ApiError(406,"NOT_ACCEPTABLE","请求的响应格式不可用"));
    }
    @ExceptionHandler(Exception.class)
    public ResponseEntity<Map<String,Object>> unexpected(Exception e) {
        LoggerFactory.getLogger(Errors.class).error("Request failed: {}",e.getClass().getSimpleName());
        return business(new ApiError(503,"DEPENDENCY_UNAVAILABLE","操作失败，请稍后重试"));
    }
}
