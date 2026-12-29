package com.cabin.identity.domain;

import java.util.List;

public final class IdentityException extends RuntimeException {
    public final int status;
    public final String code;
    public final Object details;

    public IdentityException(int status, String code, String message) {
        this(status, code, message, List.of());
    }

    public IdentityException(int status, String code, String message, Object details) {
        super(message);
        this.status = status;
        this.code = code;
        this.details = details;
    }

    public static IdentityException invalid(String code, String message, String field) {
        return new IdentityException(422, code, message, field == null ? List.of() : List.of(java.util.Map.of("field", field)));
    }

    public static IdentityException unauthorized(String message) {
        return new IdentityException(401, "UNAUTHENTICATED", message);
    }

    public static IdentityException forbidden(String message) {
        return new IdentityException(403, "FORBIDDEN", message);
    }

    public static IdentityException conflict(String code, String message) {
        return new IdentityException(409, code, message);
    }

    public static IdentityException missing(String message) {
        return new IdentityException(404, "NOT_FOUND", message);
    }
}
