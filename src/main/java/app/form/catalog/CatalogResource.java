package app.form.catalog;

import java.util.Arrays;
import java.util.Set;

enum CatalogResource {
    PRODUCT_CATEGORIES("product-categories", null, "", names("product_category")),
    FAMILIES("families", "family", "category", """
            SELECT f.id AS recordId, f.code, %s AS name, pc.code AS category
            FROM product_family f JOIN product_category pc ON pc.id = f.category_id
            """.formatted(name("f"))),
    PRODUCTS("products", "product", "family category", """
            SELECT p.id AS recordId, p.code, %s AS name, f.code AS family, pc.code AS category
            FROM product_model p JOIN product_family f ON f.id = p.family_id
            JOIN product_category pc ON pc.id = f.category_id
            """.formatted(name("p"))),
    CONFIGURATIONS("configurations", "configuration", "family product revision status group", """
            SELECT rv.id AS recordId, c.code, %s AS name, m.code AS product, f.code AS family,
                c.frame, c.mounting, g.code AS frameGroup, rv.revision,
                rv.manufacturer_revision AS manufacturerRevision, rv.validation_status AS validationStatus
            FROM configuration_revision rv JOIN configuration c ON c.id = rv.configuration_id
            JOIN product_model m ON m.id = c.model_id JOIN product_family f ON f.id = m.family_id
            LEFT JOIN frame_group g ON g.id = c.frame_group_id
            WHERE rv.validation_status <> 'PENDING_REVIEW'
            """.formatted(name("c"))),
    COMPONENTS("components", "component", "family category kind status region characteristic", """
            SELECT c.id AS recordId, c.code, %s AS name, cc.code AS category, f.code AS family,
                CASE WHEN :locale = 'pt-BR' THEN c.description_pt ELSE c.description_en END AS description,
                c.kind, c.part_number AS partNumber, c.validation_status AS validationStatus, %s
            FROM component c JOIN component_category cc ON cc.id = c.category_id
            LEFT JOIN product_family f ON f.id = c.family_id
            %s WHERE c.validation_status <> 'PENDING_REVIEW' AND %s
            """.formatted(name("c"), evidenceColumns(), evidenceJoin("c"), publicEvidence("c"))),
    COMPONENT_ALIASES("component-aliases", null, "component", """
            SELECT a.id AS recordId, CONCAT(co.code, '-alias-', a.id) AS code, a.name,
                co.code AS component, a.locale
            FROM component_alias a JOIN component co ON co.id = a.component_id
            WHERE co.validation_status = 'VERIFIED' AND %s
            """.formatted(accessibleEvidence("co"))),
    PART_REVISIONS("part-revisions", null, "component status", """
            SELECT pr.id AS recordId, pr.revision AS code, %s AS name, co.code AS component,
                pr.revision AS partRevision, %s AS material, pr.validation_status AS validationStatus, %s
            FROM part_revision pr JOIN component co ON co.id = pr.component_id
            LEFT JOIN material mt ON mt.id = pr.material_id AND mt.validation_status = 'VERIFIED' AND %s
            %s WHERE pr.validation_status <> 'PENDING_REVIEW'
                AND co.validation_status <> 'PENDING_REVIEW' AND %s AND %s
            """.formatted(name("co"), name("mt"), evidenceColumns(), accessibleEvidence("mt"),
            evidenceJoin("pr"), publicEvidence("pr"), accessibleEvidence("co"))),
    CHARACTERISTICS("characteristics", null, "configuration revision component partRevision status kind scope", """
            SELECT claim.id AS recordId, d.code, %s AS name, d.kind, c.code AS configuration,
                rv.revision, co.code AS component, pr.revision AS partRevision,
                claim.value_text AS valueText, claim.value_number AS valueNumber, claim.unit,
                claim.tolerance_minus AS toleranceMinus, claim.tolerance_plus AS tolerancePlus,
                claim.validation_status AS validationStatus, %s
            FROM technical_claim claim JOIN attribute_definition d ON d.code = claim.attribute_code
            LEFT JOIN configuration_revision rv ON rv.id = claim.configuration_revision_id
            LEFT JOIN configuration c ON c.id = rv.configuration_id
            LEFT JOIN part_revision pr ON pr.id = claim.part_revision_id
            LEFT JOIN component co ON co.id = COALESCE(claim.component_id, pr.component_id)
            %s WHERE claim.validation_status <> 'PENDING_REVIEW'
                AND COALESCE(rv.validation_status, '') <> 'PENDING_REVIEW'
                AND COALESCE(co.validation_status, '') <> 'PENDING_REVIEW'
                AND COALESCE(pr.validation_status, '') <> 'PENDING_REVIEW' AND %s AND %s AND %s
            """.formatted(name("d"), evidenceColumns(), evidenceJoin("claim"),
            publicEvidence("claim"), accessibleEvidence("co"), accessibleEvidence("pr"))),
    REGIONS("regions", null, "", names("assembly_region")),
    SOURCES("sources", null, "status", """
            SELECT id AS recordId, source_key AS code, title AS name, document_code AS documentCode,
                url_document_code AS urlDocumentCode, revision, source_url AS sourceUrl,
                rights_note AS rightsNote, published_on AS publishedOn, consulted_on AS consultedOn,
                validation_status AS validationStatus
            FROM data_source WHERE access_level = 'PUBLIC' AND source_key IS NOT NULL
            """),
    GLOSSARY("glossary", null, "", """
            SELECT t.id AS recordId, t.code, %s AS name,
                CASE WHEN :locale = 'pt-BR' THEN t.definition_pt ELSE t.definition_en END AS definition,
                t.validation_status AS validationStatus, %s
            FROM glossary_term t %s WHERE t.validation_status <> 'PENDING_REVIEW' AND %s
            """.formatted(name("t"), evidenceColumns(), evidenceJoin("t"), publicEvidence("t"))),
    MODELS("models-3d", null, "family configuration revision status", """
            SELECT g.id AS recordId, g.code, %s AS name, f.code AS family, c.code AS configuration,
                rv.revision, g.format, g.structure, g.access_level AS accessLevel, g.asset_sha256 AS assetRevision,
                g.validation_status AS validationStatus, %s
            FROM model_3d g JOIN product_family f ON f.id = g.family_id
            LEFT JOIN configuration_revision rv ON rv.id = g.configuration_revision_id
            LEFT JOIN configuration c ON c.id = rv.configuration_id
            %s WHERE g.access_level IN ('PUBLIC','LOCAL_EVALUATION') AND g.validation_status <> 'PENDING_REVIEW'
                AND COALESCE(rv.validation_status, '') <> 'PENDING_REVIEW' AND %s
            """.formatted(name("g"), evidenceColumns(), evidenceJoin("g"), publicEvidence("g"))),
    DOCUMENTS("documents", null, "family configuration revision status", """
            SELECT d.id AS recordId, d.code, ds.title AS name, d.kind, ds.source_key AS source,
                ds.document_code AS documentCode, ds.revision AS documentRevision, ds.source_url AS sourceUrl,
                ds.rights_note AS rightsNote, ds.consulted_on AS consultedOn,
                COALESCE(f.code, cf.code) AS family, c.code AS configuration, rv.revision,
                ds.validation_status AS validationStatus
            FROM technical_document d JOIN data_source ds ON ds.id = d.data_source_id
            LEFT JOIN product_family f ON f.id = d.family_id
            LEFT JOIN configuration_revision rv ON rv.id = d.configuration_revision_id
            LEFT JOIN configuration c ON c.id = rv.configuration_id
            LEFT JOIN product_model pm ON pm.id = c.model_id
            LEFT JOIN product_family cf ON cf.id = pm.family_id
            WHERE ds.access_level = 'PUBLIC'
            """),
    FRAME_GROUPS("frame-groups", null, "family", """
            SELECT g.id AS recordId, g.code, %s AS name, f.code AS family,
                g.frame_min AS frameMin, g.frame_max AS frameMax
            FROM frame_group g JOIN product_family f ON f.id = g.family_id
            """.formatted(name("g"))),
    COMPONENT_CATEGORIES("component-categories", null, "", names("component_category")),
    REPRESENTATIONS("representations-2d", null, "group configuration revision status", """
            SELECT r.id AS recordId, r.code, %s AS name, g.code AS frameGroup, c.code AS configuration,
                rv.revision, r.validation_status AS validationStatus, %s
            FROM representation_2d r LEFT JOIN frame_group g ON g.id = r.frame_group_id
            LEFT JOIN configuration_revision rv ON rv.id = r.configuration_revision_id
            LEFT JOIN configuration c ON c.id = rv.configuration_id
            %s WHERE r.access_level = 'PUBLIC' AND r.validation_status <> 'PENDING_REVIEW'
                AND COALESCE(rv.validation_status, '') <> 'PENDING_REVIEW' AND %s
            """.formatted(name("r"), evidenceColumns(), evidenceJoin("r"), publicEvidence("r"))),
    VISUAL_CALLOUTS("visual-callouts", null, "component group representation", """
            SELECT callout.id AS recordId, callout.code, %s AS name,
                co.code AS component, r.code AS representation, g.code AS frameGroup,
                callout.source_label AS sourceLabel, callout.validation_status AS validationStatus, %s
            FROM visual_callout callout JOIN representation_2d r ON r.id = callout.representation_id
            JOIN component co ON co.id = callout.component_id LEFT JOIN frame_group g ON g.id = r.frame_group_id
            %s WHERE r.access_level = 'PUBLIC' AND callout.validation_status <> 'PENDING_REVIEW'
                AND r.validation_status <> 'PENDING_REVIEW' AND co.validation_status <> 'PENDING_REVIEW'
                AND %s AND %s
            """.formatted(name("co"), evidenceColumns(), evidenceJoin("r"),
            publicEvidence("r"), accessibleEvidence("co"))),
    INSTANCES("assembly-instances", null, "configuration revision component region status", """
            SELECT i.id AS recordId, i.code, %s AS name, c.code AS configuration, rv.revision,
                a.code AS assembly, a.revision AS assemblyRevision, co.code AS component,
                pr.revision AS partRevision, r.code AS region, i.quantity,
                i.validation_status AS validationStatus, %s
            FROM assembly_instance i JOIN assembly a ON a.id = i.assembly_id
            JOIN configuration_revision rv ON rv.id = a.configuration_revision_id
            JOIN configuration c ON c.id = rv.configuration_id
            JOIN part_revision pr ON pr.id = i.part_revision_id
            JOIN component co ON co.id = pr.component_id LEFT JOIN assembly_region r ON r.id = i.region_id
            %s WHERE i.validation_status <> 'PENDING_REVIEW'
                AND a.validation_status <> 'PENDING_REVIEW' AND pr.validation_status <> 'PENDING_REVIEW'
                AND co.validation_status <> 'PENDING_REVIEW' AND rv.validation_status <> 'PENDING_REVIEW'
                AND %s AND %s AND %s AND %s
            """.formatted(name("co"), evidenceColumns(), evidenceJoin("i"), publicEvidence("i"),
            accessibleEvidence("a"), accessibleEvidence("pr"), accessibleEvidence("co"))),
    MAPPINGS("geometry-mappings", null, "configuration revision component status", """
            SELECT gm.id AS recordId, i.code, %s AS name, c.code AS configuration, rv.revision,
                a.code AS assembly, a.revision AS assemblyRevision, co.code AS component,
                r.code AS region, callout.code AS visualCallout, rep.code AS representation2d,
                model.code AS model3d, gm.geometry_key AS geometryKey, model.asset_sha256 AS assetRevision,
                gm.validation_status AS validationStatus, %s
            FROM geometry_mapping gm JOIN assembly_instance i ON i.id = gm.assembly_instance_id
            JOIN assembly a ON a.id = i.assembly_id
            JOIN configuration_revision rv ON rv.id = a.configuration_revision_id
            JOIN configuration c ON c.id = rv.configuration_id
            JOIN part_revision pr ON pr.id = i.part_revision_id JOIN component co ON co.id = pr.component_id
            LEFT JOIN assembly_region r ON r.id = i.region_id
            LEFT JOIN visual_callout callout ON callout.id = gm.visual_callout_id
            LEFT JOIN representation_2d rep ON rep.id = callout.representation_id
            LEFT JOIN model_3d model ON model.id = gm.model_3d_id
            %s WHERE gm.validation_status <> 'PENDING_REVIEW' AND i.validation_status <> 'PENDING_REVIEW'
                AND a.validation_status <> 'PENDING_REVIEW' AND pr.validation_status <> 'PENDING_REVIEW'
                AND co.validation_status <> 'PENDING_REVIEW' AND rv.validation_status <> 'PENDING_REVIEW'
                AND COALESCE(rep.validation_status, '') <> 'PENDING_REVIEW'
                AND COALESCE(callout.validation_status, '') <> 'PENDING_REVIEW'
                AND COALESCE(model.validation_status, '') <> 'PENDING_REVIEW'
                AND %s AND %s AND %s AND %s AND %s AND %s AND %s
                AND (rep.id IS NULL OR rep.access_level = 'PUBLIC')
                AND (model.id IS NULL OR model.access_level = 'PUBLIC')
            """.formatted(name("co"), evidenceColumns(), evidenceJoin("gm"), publicEvidence("gm"),
            accessibleEvidence("i"), accessibleEvidence("a"), accessibleEvidence("pr"),
            accessibleEvidence("co"), accessibleEvidence("rep"), accessibleEvidence("model")));

    final String route;
    final String searchType;
    final Set<String> filters;
    final String sql;

    CatalogResource(String route, String searchType, String filters, String sql) {
        this.route = route;
        this.searchType = searchType;
        this.filters = filters.isEmpty() ? Set.of() : Set.of(filters.split(" "));
        this.sql = sql.strip();
    }

    static CatalogResource fromRoute(String request) {
        return Arrays.stream(values()).filter(value -> value.route.equals(request))
                .findFirst().orElseThrow(CatalogProblem::missing);
    }

    static String name(String table) {
        return "CASE WHEN :locale = 'pt-BR' THEN " + table + ".name_pt ELSE " + table + ".name_en END";
    }

    static String names(String table) {
        return "SELECT t.id AS recordId, t.code, " + name("t") + " AS name FROM " + table + " t";
    }

    static String evidenceColumns() {
        return """
                ds.source_key AS source, ds.document_code AS documentCode, ds.revision AS documentRevision,
                dref.code AS document, e.page, e.locator, e.consulted_on AS consultedOn
                """.strip();
    }

    static String evidenceJoin(String table) {
        return "LEFT JOIN evidence e ON e.id = " + table + ".evidence_id "
                + "LEFT JOIN data_source ds ON ds.id = e.source_id "
                + "LEFT JOIN technical_document dref ON dref.id = e.technical_document_id";
    }

    static String publicEvidence(String table) {
        return "(" + table + ".evidence_id IS NULL OR ds.access_level = 'PUBLIC')";
    }

    static String accessibleEvidence(String table) {
        return "(" + table + ".evidence_id IS NULL OR EXISTS (SELECT 1 FROM evidence ev "
                + "JOIN data_source src ON src.id = ev.source_id WHERE ev.id = " + table
                + ".evidence_id AND src.access_level = 'PUBLIC'))";
    }
}
