package com.airplane.technical;

import java.util.Map;

public final class ApiError extends RuntimeException {
    public final int status;
    public final String code;
    public final Object details;

    public ApiError(int status, String code, String message) {
        this(status, code, message, Map.of());
    }

    public ApiError(int status, String code, String message, Object details) {
        super(message);
        this.status = status;
        this.code = code;
        this.details = details;
    }

    public static ApiError invalid(String code, String message) {
        return new ApiError(422, code, message);
    }

    public static ApiError denied() {
        return new ApiError(403, "FORBIDDEN", "当前账号无权执行该操作");
    }

    public static ApiError conflict(String code, String message) {
        return new ApiError(409, code, message);
    }

    public static ApiError missing(String name) {
        return new ApiError(404, "NOT_FOUND", name + "不存在");
    }
}
