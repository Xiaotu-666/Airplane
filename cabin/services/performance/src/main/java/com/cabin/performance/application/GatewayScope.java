package com.cabin.performance.application;

import java.security.Principal;

/**
 * Per-request effective data grant supplied by the trusted gateway. When absent, the service keeps
 * its legacy single-operator configuration unchanged.
 */
public final class GatewayScope {
    private GatewayScope() {}

    public record Scope(String actorId, String role, String grant, String scopeId) {}

    private static final ThreadLocal<Scope> CURRENT = new ThreadLocal<>();

    public static Scope current() {
        return CURRENT.get();
    }

    public static String operator(Principal authenticated) {
        Scope effective = current();
        return effective == null ? authenticated.getName() : effective.actorId();
    }

    public static void set(Scope scope) {
        CURRENT.set(scope);
    }

    public static void clear() {
        CURRENT.remove();
    }
}
