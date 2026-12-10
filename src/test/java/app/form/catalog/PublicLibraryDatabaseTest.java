package app.form.catalog;

import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.condition.EnabledIfEnvironmentVariable;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc;
import org.springframework.test.web.servlet.MockMvc;

import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.header;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest(properties = "form.access-mode=hosted-public")
@AutoConfigureMockMvc
@EnabledIfEnvironmentVariable(named = "FORM_ENGINEERING_DB_TEST", matches = "true")
class PublicLibraryDatabaseTest {
    private static final String API = "/api/v1/catalog/";
    @Autowired MockMvc mvc;

    @Test
    void motorsAndPilotDevicesExposeTheirOwnPublicCatalogFacts() throws Exception {
        mvc.perform(get(API + "configurations").param("code", "16771964"))
                .andExpect(status().isOk()).andExpect(header().doesNotExist("WWW-Authenticate"))
                .andExpect(jsonPath("$.items[0].frame").value("W63"))
                .andExpect(jsonPath("$.items[0].mounting").value("B3T"));
        mvc.perform(get(API + "characteristics").param("configuration", "16771964").param("code", "power"))
                .andExpect(status().isOk()).andExpect(jsonPath("$.items[0].valueNumber").value(0.25))
                .andExpect(jsonPath("$.items[0].unit").value("HP"))
                .andExpect(jsonPath("$.items[0].source").value("weg-sku-16771964"));
        mvc.perform(get(API + "characteristics").param("configuration", "14943531").param("code", "phases"))
                .andExpect(status().isOk()).andExpect(jsonPath("$.items[0].valueNumber").value(1))
                .andExpect(jsonPath("$.items[0].source").value("weg-sku-14943531"));
        mvc.perform(get(API + "products").param("category", "industrial-automation").param("size", "1").param("page", "1"))
                .andExpect(status().isOk()).andExpect(jsonPath("$.totalElements").value(2))
                .andExpect(jsonPath("$.items[0].code").value("12930830"))
                .andExpect(jsonPath("$.items[0].family").value("csw"));
        mvc.perform(get(API + "characteristics").param("configuration", "12930830").param("code", "voltage"))
                .andExpect(status().isOk()).andExpect(jsonPath("$.items[0].valueNumber").value(24))
                .andExpect(jsonPath("$.items[0].unit").value("V")).andExpect(jsonPath("$.items[0].page").value(45));
        mvc.perform(get(API + "characteristics").param("configuration", "12891184").param("code", "normally-open-contacts"))
                .andExpect(status().isOk()).andExpect(jsonPath("$.items[0].valueNumber").value(1))
                .andExpect(jsonPath("$.items[0].source").value("weg-csw-50009820")).andExpect(jsonPath("$.items[0].page").value(34));
    }

    @Test
    void findsBilingualNamesAndPhysicalSparePartsWithoutAssumingCompatibility() throws Exception {
        mvc.perform(get(API + "search").param("type", "product").param("q", "sinaleiro").param("locale", "pt-BR"))
                .andExpect(status().isOk()).andExpect(jsonPath("$.items[0].code").value("12930830"));
        mvc.perform(get(API + "search").param("type", "product").param("q", "contact block").param("locale", "en-US"))
                .andExpect(status().isOk()).andExpect(jsonPath("$.items[0].code").value("12891184"));
        mvc.perform(get(API + "components").param("kind", "PART").param("family", "w22").param("sort", "code"))
                .andExpect(status().isOk()).andExpect(jsonPath("$.totalElements").value(2))
                .andExpect(jsonPath("$.items[0].partNumber").value("FAN-E63")).andExpect(jsonPath("$.items[0].page").value(113))
                .andExpect(jsonPath("$.items[1].partNumber").value("FCO-E63")).andExpect(jsonPath("$.items[1].page").value(118));
        mvc.perform(get(API + "search").param("type", "component").param("q", "replacement fan").param("locale", "pt-BR"))
                .andExpect(status().isOk()).andExpect(jsonPath("$.items[0].code").value("FAN-E63"))
                .andExpect(jsonPath("$.items[0].kind").value("PART"));
        mvc.perform(get(API + "components").param("code", "FAN-E63").param("kind", "CONCEPT"))
                .andExpect(status().isOk()).andExpect(jsonPath("$.totalElements").value(0));
        mvc.perform(get(API + "components").param("kind", "DIMENSIONAL")).andExpect(status().isBadRequest());
        mvc.perform(get(API + "characteristics").param("kind", "PART")).andExpect(status().isBadRequest());
        mvc.perform(get(API + "compatibility").param("configuration", "16771964")
                        .param("revision", "catalog-summary-2026-12").param("component", "FAN-E63"))
                .andExpect(status().isOk()).andExpect(jsonPath("$.status").value("UNKNOWN"));
    }
}
