package com.cabin.personnel.api.exception;

import jakarta.servlet.http.HttpServletRequest;
import java.util.*;
import org.springframework.dao.*;
import org.springframework.http.*;
import org.springframework.http.converter.HttpMessageNotReadableException;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.bind.ServletRequestBindingException;
import org.springframework.web.bind.MethodArgumentNotValidException;
import org.springframework.web.method.annotation.*;

@RestControllerAdvice
public class ApiErrors {
    @ExceptionHandler(org.springframework.web.multipart.MultipartException.class)
    ResponseEntity<?> upload(HttpServletRequest request) {
        return failure(Problem.invalid("请上传不超过 4 MiB 的 CSV 文件"),request);
    }
    public static Map<String,Object> body(Problem problem,HttpServletRequest request) {
        return Map.of("code",problem.code,"message",problem.getMessage(),
            "traceId",String.valueOf(request.getAttribute("traceId")),"details",problem.details);
    }

    @ExceptionHandler
    ResponseEntity<?> failure(Problem problem,HttpServletRequest request) {
        return ResponseEntity.status(problem.status).body(body(problem,request));
    }

    @ExceptionHandler({MethodArgumentNotValidException.class,HandlerMethodValidationException.class,
        HttpMessageNotReadableException.class,MethodArgumentTypeMismatchException.class,ServletRequestBindingException.class})
    ResponseEntity<?> invalid(HttpServletRequest request) {
        return failure(Problem.invalid("请检查必填字段、编码、日期、枚举或请求头"),request);
    }

    @ExceptionHandler({OptimisticLockingFailureException.class,PessimisticLockingFailureException.class})
    ResponseEntity<?> stale(HttpServletRequest request) { return failure(Problem.stale(),request); }

    @ExceptionHandler(DataIntegrityViolationException.class)
    ResponseEntity<?> conflict(HttpServletRequest request) {
        return failure(new Problem(409,"DATA_CONFLICT","编号或数据约束冲突"),request);
    }
}
