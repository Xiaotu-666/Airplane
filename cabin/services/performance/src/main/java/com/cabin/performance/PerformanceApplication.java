package com.cabin.performance;

import com.cabin.performance.api.ServiceAuthentication;
import jakarta.servlet.DispatcherType;
import com.zaxxer.hikari.HikariConfig;
import com.zaxxer.hikari.HikariDataSource;
import org.flywaydb.core.Flyway;
import org.springframework.context.annotation.ComponentScan;
import org.springframework.context.annotation.Configuration;
import org.springframework.context.annotation.PropertySource;
import org.springframework.http.converter.HttpMessageConverters;
import org.springframework.http.converter.json.JacksonJsonHttpMessageConverter;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.namedparam.NamedParameterJdbcTemplate;
import org.springframework.jdbc.support.JdbcTransactionManager;
import org.springframework.security.config.annotation.web.configuration.EnableWebSecurity;
import org.springframework.security.core.userdetails.User;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.security.provisioning.InMemoryUserDetailsManager;
import org.springframework.transaction.annotation.EnableTransactionManagement;
import org.springframework.transaction.support.TransactionTemplate;
import org.springframework.web.servlet.config.annotation.EnableWebMvc;
import org.springframework.web.servlet.config.annotation.ResourceHandlerRegistry;
import org.springframework.web.servlet.config.annotation.WebMvcConfigurer;
import tools.jackson.databind.DeserializationFeature;
import tools.jackson.databind.PropertyNamingStrategies;
import tools.jackson.databind.json.JsonMapper;
import javax.sql.DataSource;
import org.springframework.context.annotation.Bean;
import org.springframework.scheduling.annotation.EnableScheduling;
import org.springframework.security.config.annotation.web.builders.HttpSecurity;
import org.springframework.security.config.http.SessionCreationPolicy;
import org.springframework.security.web.SecurityFilterChain;
import org.springframework.security.web.authentication.www.BasicAuthenticationFilter;
import org.springframework.core.env.Environment;

import static org.springframework.security.config.Customizer.withDefaults;

@Configuration
@ComponentScan("com.cabin.performance")
@PropertySource("classpath:performance.properties")
@EnableWebMvc
@EnableWebSecurity
@EnableTransactionManagement
@EnableScheduling
public class PerformanceApplication implements WebMvcConfigurer {
    @Bean
    JsonMapper jsonMapper() {
        return JsonMapper.builder().propertyNamingStrategy(PropertyNamingStrategies.SNAKE_CASE)
                .enable(DeserializationFeature.FAIL_ON_UNKNOWN_PROPERTIES).build();
    }

    @Override
    public void configureMessageConverters(HttpMessageConverters.ServerBuilder converters) {
        converters.withJsonConverter(new JacksonJsonHttpMessageConverter(jsonMapper()));
    }

    @Override
    public void addResourceHandlers(ResourceHandlerRegistry resources) {
        resources.addResourceHandler("/performance/**").addResourceLocations("/performance/");
    }

    @Bean(destroyMethod = "close")
    HikariDataSource dataSource(Environment env) {
        String url = env.getRequiredProperty("performance.db.url");
        if (!url.startsWith("jdbc:mysql://")) throw new IllegalArgumentException("请配置绩效服务 MySQL JDBC 地址");
        if (env.getRequiredProperty("performance.db.migrate", Boolean.class)) {
            String password = env.getRequiredProperty("performance.db.migration-password");
            if (password.isBlank()) throw new IllegalArgumentException("请配置数据库迁移密码");
            Flyway.configure().dataSource(url, env.getRequiredProperty("performance.db.migration-user"), password)
                    .locations("classpath:db/migration").load().migrate();
        }
        HikariConfig pool = new HikariConfig();
        pool.setJdbcUrl(url);
        pool.setUsername(env.getRequiredProperty("performance.db.user"));
        pool.setPassword(env.getRequiredProperty("performance.db.password"));
        pool.setPoolName("performance-db");
        pool.setConnectionTimeout(5000);
        return new HikariDataSource(pool);
    }

    @Bean
    JdbcTemplate jdbcTemplate(DataSource source) { return new JdbcTemplate(source); }

    @Bean
    NamedParameterJdbcTemplate namedJdbcTemplate(JdbcTemplate jdbc) { return new NamedParameterJdbcTemplate(jdbc); }

    @Bean
    JdbcTransactionManager transactionManager(DataSource source) { return new JdbcTransactionManager(source); }

    @Bean
    TransactionTemplate transactionTemplate(JdbcTransactionManager manager) { return new TransactionTemplate(manager); }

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
                        .requestMatchers("/internal/v1/calculation-tasks/*/authorization")
                            .hasAnyAuthority("event", "personnel")
                        .requestMatchers("/internal/v1/result-versions/*/indicators")
                            .hasAnyAuthority("event", "personnel", "workflow")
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
