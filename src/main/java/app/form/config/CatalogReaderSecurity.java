package app.form.config;

import jakarta.servlet.http.HttpServletResponse;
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
import org.springframework.security.web.AuthenticationEntryPoint;
import org.springframework.security.web.SecurityFilterChain;
import org.springframework.security.web.header.writers.ReferrerPolicyHeaderWriter.ReferrerPolicy;

@Configuration
@ConditionalOnProperty(name = "form.access-mode", havingValue = "hosted-catalog")
class CatalogReaderSecurity {

    @Bean
    PasswordEncoder catalogReaderPasswordEncoder() {
        return new BCryptPasswordEncoder();
    }

    @Bean
    UserDetailsService catalogReader(@Value("${FORM_CATALOG_READER_PASSWORD:}") String password,
            PasswordEncoder encoder) {
        if (password.isBlank()) return new InMemoryUserDetailsManager();
        if (!password.matches("[A-Za-z0-9+/=_-]{32,64}")) {
            throw new IllegalArgumentException("FORM_CATALOG_READER_PASSWORD requires a generated 32–64 character token.");
        }
        return new InMemoryUserDetailsManager(User.withUsername("form-reader")
                .password(encoder.encode(password)).roles("CATALOG_READER").build());
    }

    @Bean
    @Order(1)
    SecurityFilterChain catalogReaderChain(HttpSecurity http) throws Exception {
        AuthenticationEntryPoint challenge = (request, response, failure) -> {
            response.setHeader(HttpHeaders.WWW_AUTHENTICATE, "Basic realm=\"FORM Catalog\", charset=\"UTF-8\"");
            response.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
        };
        return http.securityMatcher("/api/v1/catalog/*")
                .authorizeHttpRequests(requests -> requests
                        .requestMatchers(HttpMethod.GET, "/api/v1/catalog/*").hasRole("CATALOG_READER")
                        .anyRequest().denyAll())
                .httpBasic(basic -> basic.authenticationEntryPoint(challenge))
                .exceptionHandling(errors -> errors.authenticationEntryPoint(challenge))
                .requestCache(cache -> cache.disable())
                .sessionManagement(session -> session.sessionCreationPolicy(SessionCreationPolicy.STATELESS))
                .headers(headers -> headers
                        .contentSecurityPolicy(policy -> policy
                                .policyDirectives("default-src 'none'; frame-ancestors 'none'"))
                        .referrerPolicy(policy -> policy.policy(ReferrerPolicy.NO_REFERRER)))
                .build();
    }
}
