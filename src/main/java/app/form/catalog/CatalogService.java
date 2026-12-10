package app.form.catalog;

import java.util.ArrayList;
import java.util.Arrays;
import java.util.HashMap;
import java.util.HashSet;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Set;
import java.util.stream.Collectors;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
@Transactional(readOnly = true)
class CatalogService {

    private static final Set<String> PAGE_PARAMS = Set.of(
            "page", "size", "locale", "sort", "direction", "q", "code");
    private static final Set<String> PUBLIC_SORTS = Set.of("code", "name");
    private static final Set<String> SEARCH_SORTS = Set.of("code", "name", "relevance");
    private static final Set<String> TYPES = Set.of("family", "product", "configuration", "component");
    private static final String COMPONENT_TERMS = """
            OR item.partNumber LIKE :%s ESCAPE '!'
            OR EXISTS (SELECT 1 FROM component_alias ca WHERE ca.component_id = item.recordId
                AND ca.name LIKE :%s ESCAPE '!')
            OR EXISTS (SELECT 1 FROM component aliased WHERE aliased.id = item.recordId
                AND (aliased.name_pt LIKE :%s ESCAPE '!' OR aliased.name_en LIKE :%s ESCAPE '!'))
            """;
    private static final String VERIFIED_COMPONENT_CLAIM = """
            EXISTS (SELECT 1 FROM technical_claim claim
                LEFT JOIN part_revision pr ON pr.id = claim.part_revision_id
                JOIN attribute_definition attr ON attr.code = claim.attribute_code
                WHERE COALESCE(claim.component_id, pr.component_id) = item.recordId
                    AND claim.validation_status = 'VERIFIED'
                    AND COALESCE(pr.validation_status, '') <> 'PENDING_REVIEW' AND %s AND %s AND %s)
            """;
    private static final String VERIFIED_REGION = """
            EXISTS (SELECT 1 FROM assembly_instance inst
                JOIN part_revision pr ON pr.id = inst.part_revision_id
                JOIN assembly assm ON assm.id = inst.assembly_id
                JOIN assembly_region reg ON reg.id = inst.region_id
                WHERE pr.component_id = item.recordId AND inst.validation_status = 'VERIFIED'
                    AND assm.validation_status <> 'PENDING_REVIEW' AND pr.validation_status <> 'PENDING_REVIEW'
                    AND %s AND %s AND %s AND %s)
            """;

    private final CatalogReadRepository read;
    private final boolean publicDemo;

    CatalogService(CatalogReadRepository read, @Value("${form.access-mode:closed}") String accessMode) {
        this.read = read;
        this.publicDemo = "hosted-public".equals(accessMode);
    }

    CatalogPage list(String route, CatalogInput input) {
        CatalogResource resource = CatalogResource.fromRoute(route);
        Set<String> allowed = new HashSet<>(PAGE_PARAMS);
        allowed.addAll(resource.filters);
        input.allow(allowed);
        Map<String, Object> parameters = new HashMap<>();
        List<String> filters = new ArrayList<>();
        if (publicDemo && resource == CatalogResource.MODELS) {
            filters.add("item.accessLevel = 'PUBLIC'");
        }
        addFilters(input, resource, parameters, filters);
        String code = input.key("code", false);
        if (code != null) {
            filters.add("item.code = :code");
            parameters.put("code", code);
        }
        String term = input.search(false);
        if (term != null) {
            parameters.put("term", "%" + escaped(term) + "%");
            filters.add("(" + match(resource, "term") + secondaryMatch(resource) + ")");
        }
        String sql = resource.sql;
        if (sql.contains(":locale")) parameters.put("locale", input.locale());
        return page(input, sql, filters, parameters, false);
    }

    CatalogPage search(CatalogInput input) {
        Set<String> allowed = new HashSet<>(PAGE_PARAMS);
        allowed.add("type");
        input.allow(allowed);
        String type = input.option("type", null, TYPES);
        String code = input.key("code", false);
        String term = escaped(input.search(true));
        Map<String, Object> parameters = new HashMap<>();
        parameters.put("exact", term);
        parameters.put("prefix", term + "%");
        parameters.put("term", "%" + term + "%");
        parameters.put("locale", input.locale());
        List<String> filters = new ArrayList<>();
        filters.add("item.relevance > 0");
        if (code != null) {
            parameters.put("code", code);
            filters.add("item.code = :code");
        }
        String union = Arrays.stream(CatalogResource.values())
                .filter(r -> r.searchType != null && (type == null || type.equals(r.searchType)))
                .map(CatalogService::ranked)
                .collect(Collectors.joining(" UNION ALL "));
        return page(input, union, filters, parameters, true);
    }

    Comparison compare(CatalogInput input) {
        input.allow(Set.of("components", "locale"));
        String requested = input.get("components");
        if (requested == null || requested.length() > 302) {
            throw CatalogProblem.invalid("Provide two or three distinct component codes.");
        }
        List<String> codes = List.of(requested.split(",", -1));
        if (codes.size() < 2 || codes.size() > 3
                || codes.stream().anyMatch(code -> !code.matches(CatalogInput.KEY_PATTERN))
                || codes.stream().map(code -> code.toLowerCase(Locale.ROOT)).distinct().count() != codes.size()) {
            throw CatalogProblem.invalid("Provide two or three distinct component codes.");
        }
        String locale = input.locale();
        return new Comparison(codes.stream().map(code -> {
            Map<String, Object> component = component(code, locale);
            List<Map<String, Object>> claims = read.rows(
                    "SELECT * FROM (" + CatalogResource.CHARACTERISTICS.sql + ") item "
                    + "WHERE item.component = :code AND item.partRevision IS NULL "
                    + "ORDER BY item.code, item.recordId",
                    Map.of("code", code, "locale", locale), 0, 100);
            return new ComparisonItem(component, claims);
        }).toList());
    }

    Compatibility compatibility(CatalogInput input) {
        input.allow(Set.of("configuration", "revision", "component", "partRevision"));
        String configuration = input.key("configuration", true);
        String revision = input.key("revision", true);
        String component = input.key("component", true);
        String partRevision = input.key("partRevision", false);

        component(component, "pt-BR");
        if (read.count("""
                SELECT COUNT(*) FROM configuration_revision rv JOIN configuration c ON c.id = rv.configuration_id
                WHERE c.code = :configuration AND rv.revision = :revision
                    AND rv.validation_status <> 'PENDING_REVIEW'
                """, Map.of("configuration", configuration, "revision", revision)) == 0) {
            throw CatalogProblem.missing();
        }
        if (partRevision == null) return new Compatibility("UNKNOWN", null, List.of());

        List<Map<String, Object>> assertions = read.rows("""
                SELECT k.id AS recordId, k.outcome, k.validation_status AS validationStatus, %s
                FROM compatibility k JOIN configuration_revision rv ON rv.id = k.configuration_revision_id
                JOIN configuration c ON c.id = rv.configuration_id
                JOIN part_revision pr ON pr.id = k.part_revision_id JOIN component co ON co.id = pr.component_id
                %s WHERE c.code = :configuration AND rv.revision = :revision
                    AND rv.validation_status <> 'PENDING_REVIEW'
                    AND co.code = :component AND pr.revision = :partRevision
                    AND pr.validation_status <> 'PENDING_REVIEW' AND k.validation_status <> 'PENDING_REVIEW'
                    AND %s AND %s
                ORDER BY k.id
                """.formatted(CatalogResource.evidenceColumns(), CatalogResource.evidenceJoin("k"),
                CatalogResource.publicEvidence("k"), CatalogResource.accessibleEvidence("pr")),
                Map.of("configuration", configuration, "revision", revision,
                        "component", component, "partRevision", partRevision), 0, 101);

        // Avoid a positive verdict if unseen or conflicting evidence may exist.
        if (assertions.size() > 100) {
            return new Compatibility("PENDING_REVIEW", null, assertions.subList(0, 100));
        }
        var outcomes = new LinkedHashSet<Object>();
        for (var assertion : assertions) {
            if ("VERIFIED".equals(assertion.get("validationStatus"))) outcomes.add(assertion.get("outcome"));
        }
        if (outcomes.size() == 1) {
            return new Compatibility("VERIFIED", (String) outcomes.iterator().next(), assertions);
        }
        if (outcomes.size() > 1) return new Compatibility("PENDING_REVIEW", null, assertions);
        return new Compatibility("UNKNOWN", null, assertions);
    }

    private Map<String, Object> component(String code, String locale) {
        return read.rows("SELECT * FROM (" + CatalogResource.COMPONENTS.sql + ") item WHERE item.code = :code",
                Map.of("code", code, "locale", locale), 0, 1)
                .stream().findFirst().orElseThrow(CatalogProblem::missing);
    }

    private CatalogPage page(CatalogInput input, String sql, List<String> filters,
            Map<String, Object> parameters, boolean ranked) {
        input.locale();
        int page = input.integer("page", 0, 0, 10_000);
        int size = input.integer("size", 20, 1, 100);
        String sort = input.option("sort", ranked ? "relevance" : "code", ranked ? SEARCH_SORTS : PUBLIC_SORTS);
        String direction = input.option("direction", sort.equals("relevance") ? "desc" : "asc", Set.of("asc", "desc"));
        String from = " FROM (" + sql + ") item" + (filters.isEmpty() ? "" : " WHERE " + String.join(" AND ", filters));
        String order = " ORDER BY item." + sort + " " + direction + ", item.code, item.recordId"
                + (ranked ? ", item.type" : "");
        long total = read.count("SELECT COUNT(*)" + from, parameters);
        int offset = page * size;
        List<Map<String, Object>> items = offset >= total
                ? List.of() : read.rows("SELECT *" + from + order, parameters, offset, size);
        return new CatalogPage(items, page, size, total);
    }

    private static void addFilters(CatalogInput input, CatalogResource resource, Map<String, Object> parameters,
            List<String> filters) {
        for (String key : resource.filters) {
            String value = switch (key) {
                case "status" -> input.option(key, null, CatalogInput.STATUS);
                case "kind" -> input.option(key, null, resource == CatalogResource.COMPONENTS
                        ? Set.of("PART", "CONCEPT") : Set.of("TECHNICAL", "DIMENSIONAL"));
                case "scope" -> input.option(key, null, Set.of("components"));
                default -> input.key(key, false);
            };
            if (value == null) continue;
            if ("scope".equals(key)) {
                filters.add("item.component IS NOT NULL");
                continue;
            }
            if (resource == CatalogResource.COMPONENTS && "region".equals(key)) {
                filters.add(verifiedRegion("reg.code = :region"));
                parameters.put(key, value);
                continue;
            }
            if ("characteristic".equals(key)) {
                filters.add(verifiedComponentClaim("attr.code = :characteristic"));
                parameters.put(key, value);
                continue;
            }
            String column = switch (key) {
                case "status" -> "validationStatus";
                case "group" -> "frameGroup";
                default -> key;
            };
            filters.add("item." + column + " = :" + key);
            parameters.put(key, value);
        }
    }

    private static String ranked(CatalogResource resource) {
        String partFields = resource == CatalogResource.COMPONENTS
                ? "item.kind, item.partNumber, " : "NULL AS kind, NULL AS partNumber, ";
        String configurationFields = resource == CatalogResource.CONFIGURATIONS
                ? "item.product, item.revision, " : "NULL AS product, NULL AS revision, ";
        return "SELECT item.recordId, item.code, item.name, '" + resource.searchType + "' AS type, "
                + partFields + configurationFields
                + "CASE WHEN item.code LIKE :exact ESCAPE '!' THEN 4 "
                + (resource == CatalogResource.COMPONENTS ? "WHEN item.partNumber LIKE :exact ESCAPE '!' THEN 4 " : "")
                + "WHEN " + match(resource, "exact") + " THEN 3 WHEN " + match(resource, "prefix")
                + " THEN 2 WHEN " + match(resource, "term") + secondaryMatch(resource)
                + " THEN 1 ELSE 0 END AS relevance "
                + "FROM (" + resource.sql + ") item";
    }

    private static String match(CatalogResource resource, String parameter) {
        return "item.code LIKE :" + parameter + " ESCAPE '!' OR item.name LIKE :" + parameter + " ESCAPE '!' "
                + (resource == CatalogResource.COMPONENTS
                ? COMPONENT_TERMS.formatted(parameter, parameter, parameter, parameter) : "");
    }

    private static String secondaryMatch(CatalogResource resource) {
        String value = """
                (attr.code LIKE :term ESCAPE '!' OR attr.name_pt LIKE :term ESCAPE '!'
                    OR attr.name_en LIKE :term ESCAPE '!' OR claim.value_text LIKE :term ESCAPE '!'
                    OR CONCAT(TRIM(TRAILING '.' FROM TRIM(TRAILING '0' FROM CAST(claim.value_number AS CHAR))),
                        ' ', claim.unit) LIKE :term ESCAPE '!')
                """;
        return switch (resource) {
            case COMPONENTS -> " OR " + verifiedComponentClaim(value) + " OR "
                    + verifiedRegion("""
                            (reg.code LIKE :term ESCAPE '!' OR reg.name_pt LIKE :term ESCAPE '!'
                                OR reg.name_en LIKE :term ESCAPE '!')
                            """)
                    + """
                             OR EXISTS (SELECT 1 FROM component_category cat WHERE cat.code = item.category
                                AND (cat.code LIKE :term ESCAPE '!' OR cat.name_pt LIKE :term ESCAPE '!'
                                    OR cat.name_en LIKE :term ESCAPE '!'))
                            """;
            case CONFIGURATIONS -> " OR " + configurationClaim("claim.configuration_revision_id = item.recordId", value);
            case PRODUCTS -> " OR " + configurationClaim("""
                    EXISTS (SELECT 1 FROM configuration_revision rv
                        JOIN configuration cfg ON cfg.id = rv.configuration_id
                        WHERE rv.id = claim.configuration_revision_id AND cfg.model_id = item.recordId)
                    """, value);
            default -> "";
        };
    }

    private static String configurationClaim(String target, String match) {
        return """
                EXISTS (SELECT 1 FROM technical_claim claim
                    JOIN attribute_definition attr ON attr.code = claim.attribute_code
                    WHERE claim.validation_status = 'VERIFIED' AND %s AND %s AND %s)
                """.formatted(target, CatalogResource.accessibleEvidence("claim"), match);
    }

    private static String verifiedComponentClaim(String match) {
        return VERIFIED_COMPONENT_CLAIM.formatted(CatalogResource.accessibleEvidence("claim"),
                CatalogResource.accessibleEvidence("pr"), match);
    }

    private static String verifiedRegion(String match) {
        return VERIFIED_REGION.formatted(CatalogResource.accessibleEvidence("inst"),
                CatalogResource.accessibleEvidence("assm"), CatalogResource.accessibleEvidence("pr"), match);
    }

    private static String escaped(String value) {
        return value.replace("!", "!!").replace("%", "!%").replace("_", "!_");
    }

    record Comparison(List<ComparisonItem> items) {}
    record ComparisonItem(Map<String, Object> component, List<Map<String, Object>> characteristics) {}
    record Compatibility(String status, String outcome, List<Map<String, Object>> assertions) {}
}
