package com.airplane.event;
import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.scheduling.annotation.EnableScheduling;
@SpringBootApplication(scanBasePackages={"com.airplane.event","com.airplane.technical"})
@EnableScheduling
public class EventApplication {
    public static void main(String[] args) { SpringApplication.run(EventApplication.class,args); }
}
