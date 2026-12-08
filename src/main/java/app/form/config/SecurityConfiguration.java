package app.form.config;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.http.HttpMethod;
import org.springframework.security.config.annotation.web.builders.HttpSecurity;
import org.springframework.security.config.http.SessionCreationPolicy;
import org.springframework.security.web.SecurityFilterChain;
import org.springframework.security.web.header.writers.ReferrerPolicyHeaderWriter.ReferrerPolicy;

@Configuration
public class SecurityConfiguration {

    @Bean
    SecurityFilterChain securityFilterChain(HttpSecurity http,
            @Value("${form.access-mode:closed}") String accessMode) throws Exception {
        return http
                .authorizeHttpRequests(requests -> {
                    requests.requestMatchers(HttpMethod.GET, "/actuator/health").permitAll();
                    boolean local = "local".equalsIgnoreCase(accessMode);
                    if (local || "hosted-public".equals(accessMode)) {
                        requests.requestMatchers(HttpMethod.GET, "/api/v1/catalog/*").permitAll();
                    }
                    if (local) {
                        requests.requestMatchers(HttpMethod.GET, "/api/cad", "/api/cad/*/model.glb").permitAll();
                    }
                    requests.anyRequest().denyAll();
                })
                .requestCache(cache -> cache.disable())
                .sessionManagement(session -> session.sessionCreationPolicy(SessionCreationPolicy.STATELESS))
                .headers(headers -> headers
                        .contentSecurityPolicy(policy -> policy
                                .policyDirectives("default-src 'none'; frame-ancestors 'none'"))
                        .referrerPolicy(policy -> policy.policy(ReferrerPolicy.NO_REFERRER)))
                .build();
    }
}
