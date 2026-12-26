package com.medicallocker.notification.config;

import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.web.cors.CorsConfiguration;
import org.springframework.web.cors.UrlBasedCorsConfigurationSource;
import org.springframework.web.filter.CorsFilter;

import java.util.List;

/**
 * Application-wide configuration for the Notification Microservice.
 *
 * <p>Provides cross-cutting concerns such as CORS policy to allow
 * the Node.js/Express main backend and frontend clients to communicate
 * with this service.</p>
 */
@Configuration
public class AppConfig {

    /**
     * Configures a CORS filter that allows cross-origin requests
     * from any origin. In production, this should be restricted
     * to known origins (e.g., the main EHR frontend domain).
     *
     * @return a configured {@link CorsFilter} bean
     */
    @Bean
    public CorsFilter corsFilter() {
        CorsConfiguration config = new CorsConfiguration();
        config.setAllowedOriginPatterns(List.of("*"));
        config.setAllowedMethods(List.of("GET", "POST", "PUT", "DELETE", "OPTIONS"));
        config.setAllowedHeaders(List.of("*"));
        config.setAllowCredentials(true);
        config.setMaxAge(3600L);

        UrlBasedCorsConfigurationSource source = new UrlBasedCorsConfigurationSource();
        source.registerCorsConfiguration("/**", config);

        return new CorsFilter(source);
    }
}
