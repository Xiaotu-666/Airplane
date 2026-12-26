package com.cabin.performance.application;

public final class CalculationException extends RuntimeException {
    private final int httpStatus;
    private final String code;

    public CalculationException(int httpStatus, String code, String message) {
        super(message);
        this.httpStatus = httpStatus;
        this.code = code;
    }

    public int httpStatus() {
        return httpStatus;
    }

    public String code() {
        return code;
    }
}
