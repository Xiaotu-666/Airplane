package com.airplane.workflow;
import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.scheduling.annotation.EnableScheduling;
@EnableScheduling
@SpringBootApplication(scanBasePackages={"com.airplane.workflow","com.airplane.technical"})
public class WorkflowApplication {
    public static void main(String[] args) { SpringApplication.run(WorkflowApplication.class,args); }
}
