package app.form.config;

import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.security.autoconfigure.UserDetailsServiceAutoConfiguration;
import org.springframework.boot.webmvc.test.autoconfigure.WebMvcTest;
import org.springframework.context.annotation.Import;
import org.springframework.test.web.servlet.MockMvc;

import static org.springframework.security.test.web.servlet.request.SecurityMockMvcRequestPostProcessors.csrf;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.header;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@WebMvcTest(controllers = SecurityConfigurationTest.ProbeController.class,
        properties = "form.access-mode=hosted-public",
        excludeAutoConfiguration = UserDetailsServiceAutoConfiguration.class)
@Import({SecurityConfiguration.class, SecurityConfigurationTest.ProbeController.class})
class PublicCatalogSecurityTest {
    @Autowired MockMvc mvc;

    @Test
    void opensCatalogReadsWhileBlockingWritesAndLocalCad() throws Exception {
        mvc.perform(get("/api/v1/catalog/families")).andExpect(status().isOk())
                .andExpect(header().doesNotExist("WWW-Authenticate"))
                .andExpect(header().doesNotExist("Set-Cookie"));
        mvc.perform(post("/api/v1/catalog/families").with(csrf())).andExpect(status().isForbidden());
        mvc.perform(post("/api/v1/admin/characteristics").with(csrf())).andExpect(status().isForbidden());
        mvc.perform(get("/api/cad")).andExpect(status().isForbidden());
        mvc.perform(get("/api/cad/od5-b3/model.glb")).andExpect(status().isForbidden());
    }
}
