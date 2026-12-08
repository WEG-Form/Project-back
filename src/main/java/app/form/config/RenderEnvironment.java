package app.form.config;

import java.net.URI;
import java.util.Map;
import java.util.Set;
import org.springframework.boot.EnvironmentPostProcessor;
import org.springframework.boot.SpringApplication;
import org.springframework.core.env.ConfigurableEnvironment;
import org.springframework.core.env.MapPropertySource;

public class RenderEnvironment implements EnvironmentPostProcessor {
    private static final Set<String> ACCESS_MODES = Set.of("hosted-public", "hosted-catalog", "closed");

    @Override
    public void postProcessEnvironment(ConfigurableEnvironment environment, SpringApplication application) {
        if (!"true".equalsIgnoreCase(environment.getProperty("RENDER"))) return;

        String jdbcUrl = databaseUrl(environment.getProperty("FORM_DB_URL", ""));
        for (String name : new String[] {"FORM_DB_USER", "FORM_DB_PASSWORD"}) {
            if (environment.getProperty(name, "").isBlank()) {
                throw new IllegalStateException("Set " + name + " in the Render service environment.");
            }
        }
        String mode = environment.getProperty("FORM_ACCESS_MODE", "hosted-public");
        if (!ACCESS_MODES.contains(mode)) {
            throw new IllegalStateException("Render requires FORM_ACCESS_MODE=hosted-public, hosted-catalog, or closed.");
        }
        environment.getPropertySources().addFirst(new MapPropertySource("formRender", Map.of(
                "FORM_DB_URL", jdbcUrl,
                "FORM_SERVER_ADDRESS", "0.0.0.0",
                "form.access-mode", mode
        )));
    }

    static String databaseUrl(String value) {
        String mysqlUrl = value.startsWith("jdbc:") ? value.substring(5) : value;
        try {
            URI uri = URI.create(mysqlUrl);
            if ("mysql".equals(uri.getScheme()) && uri.getHost() != null
                    && uri.getUserInfo() == null && uri.getRawFragment() == null
                    && uri.getRawPath().matches("/[^/]+")) {
                return "jdbc:" + mysqlUrl;
            }
        } catch (IllegalArgumentException ignored) {
            // Report the expected shape without logging the submitted URL.
        }
        throw new IllegalStateException(
                "Set FORM_DB_URL to jdbc:mysql://host:port/database (or mysql://host:port/database). "
                + "Set the username and password separately.");
    }
}
