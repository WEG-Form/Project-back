package app.form.catalog;

import java.util.Set;
import org.springframework.util.MultiValueMap;

record CatalogInput(MultiValueMap<String, String> values) {

    static final Set<String> STATUS = Set.of("VERIFIED", "PENDING_REVIEW", "UNKNOWN",
            "NOT_APPLICABLE", "ILLUSTRATIVE", "DEPRECATED");
    static final String KEY_PATTERN = "[a-zA-Z0-9][a-zA-Z0-9._-]{0,99}";

    CatalogInput {
        if (values.values().stream().anyMatch(items -> items.size() != 1)) {
            throw CatalogProblem.invalid("Query parameters must appear only once.");
        }
    }

    void allow(Set<String> names) {
        if (!names.containsAll(values.keySet())) {
            throw CatalogProblem.invalid("Unsupported filter or query parameter.");
        }
    }

    String get(String name) {
        return values.getFirst(name);
    }

    String key(String name, boolean required) {
        String value = get(name);
        if ((value == null && required) || (value != null && !value.matches(KEY_PATTERN))) {
            throw CatalogProblem.invalid("Invalid or missing " + name + ".");
        }
        return value;
    }

    String locale() {
        return option("locale", "pt-BR", Set.of("pt-BR", "en-US"));
    }

    String option(String name, String fallback, Set<String> options) {
        String value = get(name);
        if (value == null) return fallback;
        if (!options.contains(value)) throw CatalogProblem.invalid("Invalid " + name + ".");
        return value;
    }

    int integer(String name, int fallback, int min, int max) {
        String value = get(name);
        if (value == null) return fallback;
        if (value.matches("[0-9]{1,6}")) {
            int number = Integer.parseInt(value);
            if (number >= min && number <= max) return number;
        }
        throw CatalogProblem.invalid("Invalid " + name + ".");
    }

    String search(boolean required) {
        String value = get("q");
        if (value == null && !required) return null;
        if (value == null || value.isBlank() || value.length() > 100
                || value.codePoints().anyMatch(Character::isISOControl)) {
            throw CatalogProblem.invalid("Provide a search term between 1 and 100 characters.");
        }
        return value.strip();
    }
}
