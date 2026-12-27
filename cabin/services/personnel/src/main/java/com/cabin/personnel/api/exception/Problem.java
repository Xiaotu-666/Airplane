package com.cabin.personnel.api.exception;

public class Problem extends RuntimeException {
    public final int status;
    public final String code;

    public Problem(int status,String code,String message) {
        super(message);
        this.status=status;
        this.code=code;
    }
    public static Problem forbidden() { return new Problem(403,"FORBIDDEN","无权访问该范围或执行此操作"); }
    public static Problem invalid(String message) { return new Problem(422,"INVALID_INPUT",message); }
    public static Problem stale() { return new Problem(409,"VERSION_CONFLICT","档案已更新，请刷新后重试"); }
}
