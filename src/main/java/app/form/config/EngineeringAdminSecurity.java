package app.form.config;

import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.core.annotation.Order;
import org.springframework.http.HttpHeaders;
import org.springframework.http.HttpMethod;
import org.springframework.security.config.annotation.web.builders.HttpSecurity;
import org.springframework.security.config.http.SessionCreationPolicy;
import org.springframework.security.core.userdetails.User;
import org.springframework.security.core.userdetails.UserDetailsService;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.security.provisioning.InMemoryUserDetailsManager;
import org.springframework.security.web.SecurityFilterChain;
import org.springframework.security.web.header.writers.ReferrerPolicyHeaderWriter.ReferrerPolicy;

@Configuration
@ConditionalOnProperty(name = "form.access-mode", havingValue = "local")
class EngineeringAdminSecurity {

    @Bean
    PasswordEncoder adminPasswordEncoder() {
        return new BCryptPasswordEncoder();
    }

    @Bean
    UserDetailsService engineeringAdmin(@Value("${FORM_ADMIN_PASSWORD_HASH:}") String hash) {
        if (hash.isBlank()) return new InMemoryUserDetailsManager();
        if (!hash.matches("\\$2[aby]\\$(1[0-4])\\$[./A-Za-z0-9]{53}")) {
            throw new IllegalArgumentException("FORM_ADMIN_PASSWORD_HASH must be a BCrypt hash with cost 10 to 14.");
        }
        return new InMemoryUserDetailsManager(User.withUsername("form-admin")
                .password(hash).roles("CATALOG_ADMIN").build());
    }

    @Bean
    @Order(1)
    SecurityFilterChain engineeringAdminChain(HttpSecurity http) throws Exception {
        return http.securityMatcher("/api/v1/admin", "/api/v1/admin/**")
                .authorizeHttpRequests(requests -> requests
                        .requestMatchers(HttpMethod.POST, "/api/v1/admin/characteristics").hasRole("CATALOG_ADMIN")
                        .anyRequest().denyAll())
                .httpBasic(basic -> basic.authenticationEntryPoint((request, response, failure) ->
                        unauthorized(response)))
                .exceptionHandling(errors -> errors
                        .authenticationEntryPoint((request, response, failure) -> unauthorized(response))
                        .accessDeniedHandler((request, response, failure) ->
                                problem(response, 403, "Forbidden")))
                .sessionManagement(session -> session.sessionCreationPolicy(SessionCreationPolicy.STATELESS))
                .requestCache(cache -> cache.disable())
                // The sole write requires JSON. No form-decodable POST, session or CORS route is enabled.
                .csrf(csrf -> csrf.ignoringRequestMatchers("/api/v1/admin/characteristics"))
                .headers(headers -> headers
                        .contentSecurityPolicy(policy -> policy
                                .policyDirectives("default-src 'none'; frame-ancestors 'none'"))
                        .referrerPolicy(policy -> policy.policy(ReferrerPolicy.NO_REFERRER)))
                .build();
    }

    private static void unauthorized(HttpServletResponse response) throws IOException {
        response.setHeader(HttpHeaders.WWW_AUTHENTICATE, "Basic realm=\"FORM Engineering\", charset=\"UTF-8\"");
        problem(response, 401, "Unauthorized");
    }

    private static void problem(HttpServletResponse response, int status, String title) throws IOException {
        response.setStatus(status);
        response.setHeader(HttpHeaders.CACHE_CONTROL, "no-store");
        response.setContentType("application/problem+json");
        response.getWriter().write("{\"type\":\"about:blank\",\"title\":\"" + title + "\",\"status\":" + status + "}");
    }
}
