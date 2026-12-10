package app.form.catalog;

import java.util.UUID;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.condition.EnabledIfEnvironmentVariable;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc;
import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.jdbc.UncategorizedSQLException;
import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.test.context.DynamicPropertyRegistry;
import org.springframework.test.context.DynamicPropertySource;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.transaction.annotation.Transactional;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.springframework.security.test.web.servlet.request.SecurityMockMvcRequestPostProcessors.httpBasic;
import static org.springframework.security.test.web.servlet.request.SecurityMockMvcRequestPostProcessors.user;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.header;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest(properties = "form.access-mode=local")
@AutoConfigureMockMvc
@Transactional
@EnabledIfEnvironmentVariable(named = "FORM_ENGINEERING_DB_TEST", matches = "true")
class EngineeringDatabaseTest {

    private static final String READ = "/api/v1/catalog/";
    private static final String WRITE = "/api/v1/admin/characteristics";
    private static final String PASSWORD = UUID.randomUUID().toString();
    private static final String VALID_DRAFT = """
            {
              "configuration": "12218852",
              "revision": "catalog-summary",
              "attribute": "shaft-diameter",
              "source": "w22-12218852",
              "locator": "Rollback-only test evidence",
              "valueNumber": 12.25,
              "unit": "mm",
              "toleranceMinus": 0.01,
              "tolerancePlus": 0.02
            }
            """;

    @Autowired MockMvc mvc;
    @Autowired JdbcClient db;

    @DynamicPropertySource
    static void administrator(DynamicPropertyRegistry properties) {
        String hash = new BCryptPasswordEncoder().encode(PASSWORD);
        properties.add("FORM_ADMIN_PASSWORD_HASH", () -> hash);
    }

    @Test
    void migrationsAreAppliedAndForeignKeysAreEnforced() {
        assertEquals(0, number("SELECT COUNT(asset_sha256) FROM model_3d"));
        assertEquals(8, number("SELECT COUNT(*) FROM flyway_schema_history WHERE success = 1 AND version IN ('1','2','3','4','5','6','7','8')"));
        assertThrows(DataIntegrityViolationException.class, () -> db.sql("""
                INSERT INTO evidence (source_id, consulted_on) VALUES (0, CURRENT_DATE)
                """).update());
        assertThrows(DataIntegrityViolationException.class, () -> db.sql("""
                INSERT INTO evidence (source_id, technical_document_id, consulted_on)
                SELECT s.id, d.id, CURRENT_DATE
                FROM data_source s JOIN technical_document d ON d.code = 'w22-product-summary'
                WHERE s.source_key = 'w22-cat'
                """).update());
        assertThrows(DataIntegrityViolationException.class, () -> db.sql("""
                INSERT INTO technical_claim (configuration_revision_id, attribute_code, value_number, unit, validation_status)
                SELECT id, 'shaft-diameter', 1, 'Hz', 'PENDING_REVIEW'
                FROM configuration_revision WHERE revision = 'catalog-summary'
                """).update());
        var check = assertThrows(UncategorizedSQLException.class, () -> db.sql("""
                INSERT INTO technical_claim (configuration_revision_id, attribute_code, value_number, unit, validation_status)
                SELECT id, 'shaft-diameter', 1, 'mm', 'UNKNOWN'
                FROM configuration_revision WHERE revision = 'catalog-summary'
                """).update());
        assertEquals(3819, check.getSQLException().getErrorCode());
    }

    @Test
    void servesNewProductSpecificationsAndSourceLinkedPartConcepts() throws Exception {
        mvc.perform(get(READ + "products").param("family", "w22"))
                .andExpect(status().isOk()).andExpect(jsonPath("$.totalElements").value(4));
        mvc.perform(get(READ + "products"))
                .andExpect(status().isOk()).andExpect(jsonPath("$.totalElements").value(25));
        mvc.perform(get(READ + "products").param("family", "w50"))
                .andExpect(status().isOk()).andExpect(jsonPath("$.totalElements").value(2));
        mvc.perform(get(READ + "characteristics").param("configuration", "12981436").param("code", "power"))
                .andExpect(status().isOk()).andExpect(jsonPath("$.items[0].valueNumber").value(800))
                .andExpect(jsonPath("$.items[0].unit").value("kW"))
                .andExpect(jsonPath("$.items[0].source").value("weg-sku-12981436"));
        mvc.perform(get(READ + "characteristics").param("configuration", "12808933").param("code", "supply-rating"))
                .andExpect(status().isOk()).andExpect(jsonPath("$.totalElements").value(1))
                .andExpect(jsonPath("$.items[0].valueText").value("208–230/460 V (60 Hz) · 190–220/380–415 V (50 Hz)"));
        mvc.perform(get(READ + "characteristics").param("configuration", "13692380").param("code", "voltage"))
                .andExpect(status().isOk()).andExpect(jsonPath("$.totalElements").value(2))
                .andExpect(jsonPath("$.items[0].source").value("w22-13692380"));
        mvc.perform(get(READ + "components").param("code", "w22-shaft-key").param("locale", "en-US"))
                .andExpect(status().isOk()).andExpect(jsonPath("$.items[0].name").value("Shaft key"))
                .andExpect(jsonPath("$.items[0].description").isString())
                .andExpect(jsonPath("$.items[0].kind").value("CONCEPT"))
                .andExpect(jsonPath("$.items[0].source").value("w22-exp"));
        mvc.perform(get(READ + "visual-callouts").param("component", "w22-drain"))
                .andExpect(status().isOk()).andExpect(jsonPath("$.totalElements").value(1));
        mvc.perform(get(READ + "part-revisions").param("component", "w22-drain"))
                .andExpect(status().isOk()).andExpect(jsonPath("$.totalElements").value(0));
    }

    @Test
    void administratorCreatesExactlyOneAuditedDraftAndItRemainsPrivate() throws Exception {
        int claims = number("SELECT COUNT(*) FROM technical_claim");
        int evidence = number("SELECT COUNT(*) FROM evidence");
        int audit = number("SELECT COUNT(*) FROM catalog_audit");
        mvc.perform(post(WRITE).contentType("application/json").content(VALID_DRAFT))
                .andExpect(status().isUnauthorized()).andExpect(header().exists("WWW-Authenticate"));
        mvc.perform(post(WRITE).with(httpBasic("form-admin", "incorrect")).contentType("application/json")
                .content(VALID_DRAFT)).andExpect(status().isUnauthorized());
        mvc.perform(post(WRITE).with(user("reader").roles("READER")).contentType("application/json")
                .content(VALID_DRAFT)).andExpect(status().isForbidden());
        String unsupportedField = VALID_DRAFT.replaceFirst("\\{", "{\"validationStatus\":\"VERIFIED\",");
        mvc.perform(post(WRITE).with(httpBasic("form-admin", PASSWORD))
                .contentType("application/json").content(unsupportedField))
                .andExpect(status().isBadRequest());
        assertEquals(claims, number("SELECT COUNT(*) FROM technical_claim"));
        assertEquals(audit, number("SELECT COUNT(*) FROM catalog_audit"));
        mvc.perform(post(WRITE).with(httpBasic("form-admin", PASSWORD))
                .contentType("application/x-www-form-urlencoded").content(VALID_DRAFT))
                .andExpect(status().isUnsupportedMediaType());
        mvc.perform(post(WRITE).with(httpBasic("form-admin", PASSWORD)).contentType("application/json")
                .content(VALID_DRAFT)).andExpect(status().isCreated())
                .andExpect(jsonPath("$.validationStatus").value("PENDING_REVIEW"));
        assertEquals(claims + 1, number("SELECT COUNT(*) FROM technical_claim"));
        assertEquals(evidence + 1, number("SELECT COUNT(*) FROM evidence"));
        assertEquals(audit + 1, number("SELECT COUNT(*) FROM catalog_audit"));
        assertEquals(1, number("""
                SELECT COUNT(*) FROM catalog_audit
                WHERE actor = 'form-admin' AND action = 'CREATE_CLAIM_DRAFT'
                    AND target_code = '12218852' AND details LIKE 'claimId=%'
                """));
        mvc.perform(get(READ + "characteristics").param("configuration", "12218852").param("kind", "DIMENSIONAL"))
                .andExpect(status().isOk()).andExpect(jsonPath("$.totalElements").value(0));
        mvc.perform(get(READ + "search").param("type", "configuration").param("q", "12.25 mm"))
                .andExpect(status().isOk()).andExpect(jsonPath("$.totalElements").value(0));
    }

    @Test
    void dimensionsAndScopedEvidenceAreValidatedBeforeWrite() throws Exception {
        int before = number("SELECT COUNT(*) FROM evidence");
        invalid(VALID_DRAFT.replace("\"mm\"", "\"Hz\""));
        invalid(VALID_DRAFT.replace("12.25", "-1"));
        invalid(VALID_DRAFT.replace("0.01", "12.25"));
        invalid(VALID_DRAFT.replace("0.02", "-0.1"));
        invalid(VALID_DRAFT.replace("12.25", "12.123456789"));
        mvc.perform(post(WRITE).with(httpBasic("form-admin", PASSWORD)).contentType("application/json")
                .content(VALID_DRAFT.replace("w22-12218852", "w22-cat"))).andExpect(status().isNotFound());
        assertEquals(before, number("SELECT COUNT(*) FROM evidence"));
    }

    @Test
    void restrictedDocumentsModelsAndDerivedClaimsAreAbsentFromPublicReads() throws Exception {
        db.sql("""
                INSERT INTO data_source (source_key, title, rights_note, access_level)
                VALUES ('test-restricted', 'Fixture only', 'Private rollback-only fixture', 'RESTRICTED')
                """).update();
        db.sql("""
                INSERT INTO technical_document (code, data_source_id, kind)
                SELECT 'test-document', id, 'OUTLINE' FROM data_source WHERE source_key = 'test-restricted'
                """).update();
        db.sql("""
                INSERT INTO evidence (source_id, technical_document_id, consulted_on)
                SELECT data_source_id, id, CURRENT_DATE FROM technical_document WHERE code = 'test-document'
                """).update();
        db.sql("""
                INSERT INTO representation_2d (code, name_pt, name_en, evidence_id, access_level, validation_status)
                SELECT 'test-visual', 'Fixture', 'Fixture', ev.id, 'PUBLIC', 'VERIFIED'
                FROM evidence ev JOIN technical_document d ON d.id = ev.technical_document_id
                WHERE d.code = 'test-document'
                """).update();
        db.sql("""
                INSERT INTO visual_callout (code, representation_id, component_id, source_label, validation_status)
                SELECT 'test-callout', r.id, c.id, 'Fixture', 'VERIFIED'
                FROM representation_2d r CROSS JOIN component c
                WHERE r.code = 'test-visual' AND c.code = 'w22-housing'
                """).update();
        db.sql("""
                INSERT INTO model_3d (code, name_pt, name_en, family_id, format, structure, access_level)
                SELECT 'test-model', 'Fixture', 'Fixture', id, 'STEP', 'UNKNOWN', 'RESTRICTED'
                FROM product_family WHERE code = 'w22'
                """).update();
        db.sql("""
                INSERT INTO technical_claim (configuration_revision_id, attribute_code, value_number, unit,
                    validation_status, evidence_id)
                SELECT r.id, 'shaft-diameter', 1, 'mm', 'VERIFIED', e.id
                FROM configuration_revision r CROSS JOIN evidence e
                JOIN technical_document d ON d.id = e.technical_document_id
                WHERE d.code = 'test-document' AND r.revision = 'catalog-summary'
                """).update();
        for (String url : new String[] {"sources?code=test-restricted", "documents?code=test-document",
                "models-3d?code=test-model", "characteristics?code=shaft-diameter",
                "visual-callouts?representation=test-visual", "search?type=configuration&q=shaft-diameter"}) {
            mvc.perform(get(READ + url)).andExpect(status().isOk()).andExpect(jsonPath("$.totalElements").value(0));
        }
    }

    @Test
    void compatibilityUsesExactRevisionsAndSuppressesConflicts() throws Exception {
        db.sql("""
                INSERT INTO component (code, name_pt, name_en, category_id, kind, part_number, validation_status)
                SELECT 'test-physical', 'Fixture', 'Fixture', id, 'PART', 'TEST-ONLY', 'ILLUSTRATIVE'
                FROM component_category ORDER BY id LIMIT 1
                """).update();
        db.sql("""
                INSERT INTO part_revision (component_id, revision, validation_status)
                SELECT id, 'test-r1', 'ILLUSTRATIVE' FROM component WHERE code = 'test-physical'
                """).update();
        var lookup = READ + "compatibility?configuration=12218852&revision=catalog-summary"
                + "&component=test-physical";
        mvc.perform(get(lookup)).andExpect(status().isOk()).andExpect(jsonPath("$.status").value("UNKNOWN"));
        addCompatibility("COMPATIBLE");
        mvc.perform(get(lookup + "&partRevision=test-r1")).andExpect(status().isOk())
                .andExpect(jsonPath("$.status").value("VERIFIED")).andExpect(jsonPath("$.outcome").value("COMPATIBLE"));
        mvc.perform(get(lookup + "&partRevision=test-r2")).andExpect(status().isOk())
                .andExpect(jsonPath("$.status").value("UNKNOWN"));
        addCompatibility("INCOMPATIBLE");
        mvc.perform(get(lookup + "&partRevision=test-r1")).andExpect(status().isOk())
                .andExpect(jsonPath("$.status").value("PENDING_REVIEW"))
                .andExpect(jsonPath("$.outcome").doesNotExist()).andExpect(jsonPath("$.assertions.length()").value(2));
    }

    @Test
    void pendingPartCannotBeReadOrDiscoveredByItsExactCode() throws Exception {
        db.sql("""
                INSERT INTO component (code, name_pt, name_en, category_id, kind, part_number)
                SELECT 'test-draft-part', 'Draft part', 'Draft part', id, 'PART', 'TEST-DRAFT'
                FROM component_category ORDER BY id LIMIT 1
                """).update();
        for (String url : new String[] {"components?code=test-draft-part", "search?q=TEST-DRAFT"}) {
            mvc.perform(get(READ + url)).andExpect(status().isOk())
                    .andExpect(jsonPath("$.totalElements").value(0));
        }
        mvc.perform(get(READ + "compatibility?configuration=12218852&revision=catalog-summary&component=test-draft-part"))
                .andExpect(status().isNotFound());
    }

    private void addCompatibility(String outcome) {
        db.sql("""
                INSERT INTO compatibility (configuration_revision_id, part_revision_id, outcome,
                    validation_status, evidence_id)
                SELECT r.id, p.id, :outcome, 'VERIFIED', e.id
                FROM configuration_revision r CROSS JOIN part_revision p JOIN component co ON co.id = p.component_id
                CROSS JOIN evidence e JOIN technical_document d ON d.id = e.technical_document_id
                WHERE r.revision = 'catalog-summary' AND co.code = 'test-physical' AND p.revision = 'test-r1'
                    AND d.code = 'w22-product-summary'
                ORDER BY e.id LIMIT 1
                """).param("outcome", outcome).update();
    }

    private int number(String sql) {
        return db.sql(sql).query(Integer.class).single();
    }

    private void invalid(String body) throws Exception {
        mvc.perform(post(WRITE).with(httpBasic("form-admin", PASSWORD)).contentType("application/json")
                .content(body)).andExpect(status().isBadRequest()).andExpect(jsonPath("$.status").value(400));
    }
}
