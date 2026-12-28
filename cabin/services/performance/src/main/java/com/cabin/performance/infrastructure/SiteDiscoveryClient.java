package com.cabin.performance.infrastructure;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.cloud.client.DefaultServiceInstance;
import org.springframework.cloud.client.ServiceInstance;
import org.springframework.cloud.client.discovery.DiscoveryClient;
import org.springframework.context.annotation.Conditional;
import org.springframework.stereotype.Component;

import java.net.URI;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import java.util.Set;

@Component
@Conditional(RemoteSourcesEnabled.class)
public class SiteDiscoveryClient implements DiscoveryClient {
    private final Map<String, List<ServiceInstance>> instances;

    public SiteDiscoveryClient(@Value("${performance.sources.personnel-instances}") String personnel,
                               @Value("${performance.sources.event-instances}") String event) {
        instances = Map.of("personnel", parse("personnel", personnel), "event", parse("event", event));
    }

    private static List<ServiceInstance> parse(String name, String addresses) {
        List<ServiceInstance> result = new ArrayList<>();
        for (String address : addresses.split(",", -1)) {
            URI uri = URI.create(address.strip());
            if (uri.getHost() == null || !Set.of("http", "https").contains(uri.getScheme())
                    || uri.getUserInfo() != null || uri.getRawQuery() != null || uri.getFragment() != null
                    || uri.getPort() == 0 || uri.getPort() > 65535) {
                throw new IllegalArgumentException("来源服务地址无效 " + name);
            }
            boolean tls = uri.getScheme().equals("https");
            int port = uri.getPort() == -1 ? (tls ? 443 : 80) : uri.getPort();
            // The default implementation reconstructs only scheme, host and port, dropping the site's context path.
            result.add(new DefaultServiceInstance(name + "-" + result.size(), name, uri.getHost(), port, tls) {
                @Override public URI getUri() { return uri; }
            });
        }
        return List.copyOf(result);
    }

    @Override public String description() { return "Cabin site instances"; }
    @Override public List<ServiceInstance> getInstances(String id) { return instances.getOrDefault(id, List.of()); }
    @Override public List<String> getServices() { return List.copyOf(instances.keySet()); }
}
