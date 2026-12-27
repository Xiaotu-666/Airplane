package com.cabin.performance;

import com.cabin.performance.api.ServiceAuthentication;
import jakarta.servlet.DispatcherType;
import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.context.annotation.Bean;
import org.springframework.scheduling.annotation.EnableScheduling;
import org.springframework.security.config.annotation.web.builders.HttpSecurity;
import org.springframework.security.config.http.SessionCreationPolicy;
import org.springframework.security.web.SecurityFilterChain;
import org.springframework.security.web.authentication.www.BasicAuthenticationFilter;
import org.springframework.core.env.Environment;

import static org.springframework.security.config.Customizer.withDefaults;

@SpringBootApplication
@EnableScheduling
public class PerformanceApplication {
    public static void main(String[] args) {
        SpringApplication.run(PerformanceApplication.class, args);
    }

    @Bean
    SecurityFilterChain security(HttpSecurity http, Environment environment) throws Exception {
        return http.authorizeHttpRequests(auth -> auth
                        .dispatcherTypeMatchers(DispatcherType.ERROR).permitAll()
                        .requestMatchers("/internal/v1/calculation-tasks/*/authorization")
                            .hasAnyAuthority("event", "personnel")
                        .requestMatchers("/internal/v1/input-snapshots").hasRole("USER")
                        .requestMatchers("/internal/**").hasAuthority("workflow")
                        .anyRequest().hasRole("USER"))
                .addFilterBefore(new ServiceAuthentication(environment), BasicAuthenticationFilter.class)
                .sessionManagement(session -> session.sessionCreationPolicy(SessionCreationPolicy.STATELESS))
                .csrf(csrf -> csrf.disable())
                .httpBasic(withDefaults())
                .build();
    }
}
