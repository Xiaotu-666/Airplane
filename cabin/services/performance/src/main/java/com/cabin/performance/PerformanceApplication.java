package com.cabin.performance;

import com.cabin.performance.api.ServiceAuthentication;
import com.cabin.performance.api.GatewayScopeFilter;
import jakarta.servlet.DispatcherType;
import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.context.annotation.Bean;
import org.springframework.core.env.Environment;
import org.springframework.scheduling.annotation.EnableScheduling;
import org.springframework.security.config.annotation.web.builders.HttpSecurity;
import org.springframework.security.config.http.SessionCreationPolicy;
import org.springframework.security.core.userdetails.User;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.security.provisioning.InMemoryUserDetailsManager;
import org.springframework.security.web.SecurityFilterChain;
import org.springframework.security.web.authentication.www.BasicAuthenticationFilter;

import static org.springframework.security.config.Customizer.withDefaults;

@SpringBootApplication
@EnableScheduling
public class PerformanceApplication {
    public static void main(String[] args) {
        SpringApplication.run(PerformanceApplication.class, args);
    }

    @Bean
    InMemoryUserDetailsManager users(Environment env) {
        String password = env.getRequiredProperty("performance.operator-password");
        if (password.isBlank()) throw new IllegalArgumentException("操作员密码不能为空");
        var user = User.withUsername(env.getRequiredProperty("performance.operator"))
                .password("{bcrypt}" + new BCryptPasswordEncoder().encode(password)).roles("USER").build();
        return new InMemoryUserDetailsManager(user);
    }

    @Bean
    SecurityFilterChain security(HttpSecurity http, Environment environment) throws Exception {
        return http.authorizeHttpRequests(auth -> auth
                        .dispatcherTypeMatchers(DispatcherType.ERROR).permitAll()
                        .requestMatchers("/actuator/health/liveness", "/actuator/health/readiness").permitAll()
                        .requestMatchers("/internal/v1/calculation-tasks/*/authorization")
                            .hasAnyAuthority("event", "personnel")
                        .requestMatchers("/internal/v1/result-versions/*/indicators")
                            .hasAnyAuthority("event", "personnel", "workflow")
                        .requestMatchers("/internal/v1/input-snapshots").hasRole("USER")
                        .requestMatchers("/internal/**").hasAuthority("workflow")
                        .anyRequest().hasRole("USER"))
                .addFilterBefore(new ServiceAuthentication(environment), BasicAuthenticationFilter.class)
                .addFilterBefore(new GatewayScopeFilter(environment), BasicAuthenticationFilter.class)
                .sessionManagement(session -> session.sessionCreationPolicy(SessionCreationPolicy.STATELESS))
                .csrf(csrf -> csrf.disable())
                .httpBasic(withDefaults())
                .build();
    }
}
