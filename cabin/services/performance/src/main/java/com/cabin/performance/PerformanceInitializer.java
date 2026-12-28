package com.cabin.performance;

import org.springframework.web.servlet.support.AbstractAnnotationConfigDispatcherServletInitializer;

/** Servlet container entry point. The WAR owns the DispatcherServlet, the site owns its connector. */
public class PerformanceInitializer extends AbstractAnnotationConfigDispatcherServletInitializer {
    @Override protected Class<?>[] getRootConfigClasses() { return null; }
    @Override protected Class<?>[] getServletConfigClasses() { return new Class<?>[]{PerformanceApplication.class}; }
    @Override protected String[] getServletMappings() { return new String[]{"/"}; }
}
