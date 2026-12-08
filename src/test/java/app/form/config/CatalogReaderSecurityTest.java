package app.form.config;

import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.webmvc.test.autoconfigure.WebMvcTest;
import org.springframework.context.annotation.Import;
import org.springframework.test.web.servlet.MockMvc;

import static org.springframework.security.test.web.servlet.request.SecurityMockMvcRequestPostProcessors.httpBasic;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.content;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.header;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@WebMvcTest(controllers = SecurityConfigurationTest.ProbeController.class, properties = {
        "form.access-mode=hosted-catalog",
        "FORM_CATALOG_READER_PASSWORD=" + CatalogReaderSecurityTest.PASSWORD
})
@Import({SecurityConfiguration.class, CatalogReaderSecurity.class, SecurityConfigurationTest.ProbeController.class})
class CatalogReaderSecurityTest {
    static final String PASSWORD = "form-reader-fixture-for-web-mvc-tests";
    @Autowired MockMvc mvc;

    @Test
    void catalogReadRequiresValidCredentials() throws Exception {
        mvc.perform(get("/api/v1/catalog/families")).andExpect(status().isUnauthorized());
        mvc.perform(get("/api/v1/catalog/families").with(httpBasic("form-reader", "wrong")))
                .andExpect(status().isUnauthorized());
        mvc.perform(get("/api/v1/catalog/families").with(httpBasic("form-reader", PASSWORD)))
                .andExpect(status().isOk())
                .andExpect(content().string("restricted fixture"))
                .andExpect(header().doesNotExist("Set-Cookie"));
    }

    @Test
    void readerCannotUseCadOrWriteRoutes() throws Exception {
        mvc.perform(get("/api/cad").with(httpBasic("form-reader", PASSWORD))).andExpect(status().isForbidden());
        mvc.perform(post("/api/v1/admin/characteristics").with(httpBasic("form-reader", PASSWORD)))
                .andExpect(status().isForbidden());
    }
}
