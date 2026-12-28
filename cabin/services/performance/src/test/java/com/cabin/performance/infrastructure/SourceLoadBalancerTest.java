package com.cabin.performance.infrastructure;

import com.cabin.performance.application.CalculationException;
import org.junit.jupiter.api.Test;
import java.util.Set;

import static org.junit.jupiter.api.Assertions.*;

class SourceLoadBalancerTest {
    @Test
    void roundRobinSelectsIndependentPoolsAndRejectsUnknownServices() {
        var hosts = new SiteDiscoveryClient("http://personnel-a:8082, http://personnel-b:8082", "https://events.example/site");
        var balancer = new SourceLoadBalancer(hosts);
        String first = balancer.resolve("personnel");
        assertEquals("https://events.example/site", balancer.resolve("event"));
        String second = balancer.resolve("personnel");
        assertEquals(Set.of("http://personnel-a:8082","http://personnel-b:8082"), Set.of(first, second));
        assertEquals(first, balancer.resolve("personnel"));
        assertEquals(503, assertThrows(CalculationException.class, () -> balancer.resolve("absent")).httpStatus());
    }

    @Test
    void serviceEndpointsRejectEmbeddedCredentialsAndNonHttpSchemes() {
        for (String url : new String[]{"file:///etc", "http://user:password@service", "http://event?key=test", ""}) {
            assertThrows(IllegalArgumentException.class, () -> new SiteDiscoveryClient("http://personnel", url));
        }
    }
}
