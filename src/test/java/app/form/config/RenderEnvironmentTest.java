package app.form.config;

import org.junit.jupiter.api.Test;
import org.springframework.mock.env.MockEnvironment;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.junit.jupiter.api.Assertions.assertTrue;

class RenderEnvironmentTest {
    @Test
    void normalizesMysqlUrlAndBindsRenderPortInterface() {
        MockEnvironment environment = renderEnvironment()
                .withProperty("FORM_DB_URL", "mysql://db.example.test:3306/form?sslMode=REQUIRED")
                .withProperty("FORM_DB_USER", "form_test")
                .withProperty("FORM_DB_PASSWORD", "test-only");
        new RenderEnvironment().postProcessEnvironment(environment, null);
        assertEquals("jdbc:mysql://db.example.test:3306/form?sslMode=REQUIRED",
                environment.getProperty("FORM_DB_URL"));
        assertEquals("0.0.0.0", environment.getProperty("FORM_SERVER_ADDRESS"));
        assertEquals("hosted-catalog", environment.getProperty("form.access-mode"));
    }

    @Test
    void reportsMissingDatabaseUrlBeforeHikariStarts() {
        var error = assertThrows(IllegalStateException.class,
                () -> new RenderEnvironment().postProcessEnvironment(renderEnvironment(), null));
        assertTrue(error.getMessage().contains("Set FORM_DB_URL"));
    }

    @Test
    void rejectsEmbeddedDatabaseCredentialsAndLocalAccessOnRender() {
        assertThrows(IllegalStateException.class,
                () -> RenderEnvironment.databaseUrl("mysql://user:test@db.example.test/form"));
        MockEnvironment environment = renderEnvironment()
                .withProperty("FORM_DB_URL", "jdbc:mysql://db.example.test/form")
                .withProperty("FORM_DB_USER", "form_test")
                .withProperty("FORM_DB_PASSWORD", "test-only")
                .withProperty("FORM_ACCESS_MODE", "local");
        assertThrows(IllegalStateException.class,
                () -> new RenderEnvironment().postProcessEnvironment(environment, null));
    }

    private MockEnvironment renderEnvironment() {
        return new MockEnvironment().withProperty("RENDER", "true");
    }
}
