package com.cabin.performance.infrastructure;

import com.cabin.performance.application.CalculationException;
import org.springframework.beans.factory.ObjectProvider;
import org.springframework.cloud.client.ServiceInstance;
import org.springframework.cloud.client.discovery.DiscoveryClient;
import org.springframework.cloud.client.loadbalancer.DefaultRequest;
import org.springframework.cloud.loadbalancer.core.RoundRobinLoadBalancer;
import org.springframework.cloud.loadbalancer.core.ServiceInstanceListSupplier;
import org.springframework.context.annotation.Conditional;
import org.springframework.stereotype.Component;
import reactor.core.publisher.Flux;

import java.time.Duration;
import java.util.List;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.ConcurrentMap;

@Component
@Conditional(RemoteSourcesEnabled.class)
public class SourceLoadBalancer {
    private final DiscoveryClient discovery;
    private final ConcurrentMap<String, RoundRobinLoadBalancer> pools = new ConcurrentHashMap<>();

    public SourceLoadBalancer(DiscoveryClient discovery) {
        this.discovery = discovery;
    }

    private RoundRobinLoadBalancer pool(String name) {
        ServiceInstanceListSupplier supplier = new ServiceInstanceListSupplier() {
            @Override public String getServiceId() { return name; }
            @Override public Flux<List<ServiceInstance>> get() { return Flux.just(discovery.getInstances(name)); }
        };
        return new RoundRobinLoadBalancer(new ObjectProvider<>() {
            @Override public ServiceInstanceListSupplier getObject() { return supplier; }
        }, name);
    }

    public String resolve(String service) {
        var choice = pools.computeIfAbsent(service, this::pool).choose(new DefaultRequest<>()).block(Duration.ofSeconds(2));
        if (choice == null || !choice.hasServer()) {
            throw new CalculationException(503, "DEPENDENCY_UNAVAILABLE", "来源服务无可用实例 " + service);
        }
        return choice.getServer().getUri().toString();
    }
}
