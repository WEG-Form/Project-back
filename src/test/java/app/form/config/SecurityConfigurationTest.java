package app.form.config;

import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.security.autoconfigure.UserDetailsServiceAutoConfiguration;
import org.springframework.boot.webmvc.test.autoconfigure.WebMvcTest;
import org.springframework.context.annotation.Import;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;

import static org.springframework.security.test.web.servlet.request.SecurityMockMvcRequestPostProcessors.user;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.content;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.header;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@WebMvcTest(controllers = SecurityConfigurationTest.ProbeController.class,
        excludeAutoConfiguration = UserDetailsServiceAutoConfiguration.class)
@Import({SecurityConfiguration.class, EngineeringAdminSecurity.class, SecurityConfigurationTest.ProbeController.class})
class SecurityConfigurationTest {

    @Autowired
    MockMvc mvc;

    @Test
    void permitsOnlyTheHealthReadAndAddsSecurityHeaders() throws Exception {
        mvc.perform(get("/actuator/health"))
                .andExpect(status().isOk())
                .andExpect(content().string("fixture"))
                .andExpect(header().string("X-Content-Type-Options", "nosniff"))
                .andExpect(header().string("Content-Security-Policy", "default-src 'none'; frame-ancestors 'none'"))
                .andExpect(header().doesNotExist("Set-Cookie"));
    }

    @Test
    void deniesRoutesByDefault() throws Exception {
        mvc.perform(get("/api/v1/internal"))
                .andExpect(status().isForbidden());
        mvc.perform(get("/actuator/health/db"))
                .andExpect(status().isForbidden());
        mvc.perform(post("/actuator/health"))
                .andExpect(status().isForbidden());
    }

    @Test
    void closedModeDeniesKnownCatalogCadAndAdminRoutes() throws Exception {
        mvc.perform(get("/api/v1/catalog/families")).andExpect(status().isForbidden());
        mvc.perform(get("/api/cad")).andExpect(status().isForbidden());
        mvc.perform(get("/api/cad/od5-b3/model.glb")).andExpect(status().isForbidden());
        mvc.perform(post("/api/v1/admin/characteristics").with(user("test-admin").roles("CATALOG_ADMIN")))
                .andExpect(status().isForbidden())
                .andExpect(header().doesNotExist("WWW-Authenticate"));
    }

    @RestController
    static class ProbeController {
        @GetMapping("/actuator/health")
        String health() {
            return "fixture";
        }

        @GetMapping({"/api/v1/internal", "/actuator/health/db", "/api/v1/catalog/families", "/api/cad", "/api/cad/od5-b3/model.glb"})
        String restricted() {
            return "restricted fixture";
        }
    }
}
