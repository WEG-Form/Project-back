package app.form.catalog;

import java.time.LocalDate;
import java.time.ZoneId;
import java.util.List;
import java.util.Map;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
class ClaimDraftService {

    private static final ZoneId CATALOG_ZONE = ZoneId.of("America/Sao_Paulo");
    private final CatalogReadRepository read;
    private final ClaimEvidenceRepository evidence;
    private final EngineeringClaimRepository claims;
    private final CatalogAuditRepository audit;

    ClaimDraftService(CatalogReadRepository read, ClaimEvidenceRepository evidence,
            EngineeringClaimRepository claims, CatalogAuditRepository audit) {
        this.read = read;
        this.evidence = evidence;
        this.claims = claims;
        this.audit = audit;
    }

    @Transactional
    Created create(ClaimDraft draft, String actor) {
        Map<String, Object> attribute = one(read.rows(
                "SELECT kind, value_type AS valueType FROM attribute_definition WHERE code = :code",
                Map.of("code", draft.attribute()), 0, 1));
        validateValue(draft, (String) attribute.get("kind"), (String) attribute.get("valueType"));
        if (draft.valueNumber() != null && read.count("""
                SELECT COUNT(*) FROM attribute_unit
                WHERE attribute_code = :attribute AND BINARY unit = BINARY :unit
                """, Map.of("attribute", draft.attribute(), "unit", draft.unit())) == 0) {
            throw CatalogProblem.invalid("Unit is not allowed for this attribute.");
        }

        Map<String, Object> source = one(read.rows("""
                SELECT rv.id AS revisionId, ds.id AS sourceId, td.id AS documentId
                FROM configuration_revision rv JOIN configuration c ON c.id = rv.configuration_id
                JOIN technical_document td ON td.configuration_revision_id = rv.id
                JOIN data_source ds ON ds.id = td.data_source_id
                WHERE c.code = :configuration AND rv.revision = :revision AND ds.source_key = :source
                ORDER BY td.id
                """, Map.of("configuration", draft.configuration(), "revision", draft.revision(),
                "source", draft.source()), 0, 2));
        long revisionId = id(source, "revisionId");
        long sourceId = id(source, "sourceId");
        long documentId = id(source, "documentId");
        ClaimEvidence reference = evidence.save(new ClaimEvidence(
                sourceId, documentId, draft.page(), draft.locator(), LocalDate.now(CATALOG_ZONE)));
        EngineeringClaim claim = claims.save(new EngineeringClaim(revisionId, reference.id, draft));
        audit.save(new CatalogAudit(actor, draft.configuration(), claim.id, reference.id));
        return new Created(claim.id, claim.validationStatus);
    }

    static void validateValue(ClaimDraft draft, String kind, String type) {
        boolean hasNumber = draft.valueNumber() != null;
        boolean hasText = draft.valueText() != null;
        boolean tolerance = draft.toleranceMinus() != null || draft.tolerancePlus() != null;
        boolean dimension = "DIMENSIONAL".equals(kind);
        if (hasNumber == hasText || hasNumber != "NUMERIC".equals(type)
                || hasNumber != (draft.unit() != null)) {
            throw CatalogProblem.invalid("Provide exactly one value of the attribute's declared type.");
        }
        if ((hasText && !validText(draft.valueText())) || (hasNumber && !validText(draft.unit()))
                || (draft.locator() != null && !validText(draft.locator()))
                || (draft.page() == null && draft.locator() == null)) {
            throw CatalogProblem.invalid("Provide a valid value and a source page or locator.");
        }
        if ((tolerance && !dimension) || (dimension && (!hasNumber || draft.valueNumber().signum() <= 0))
                || (draft.toleranceMinus() != null && draft.toleranceMinus().compareTo(draft.valueNumber()) >= 0)) {
            throw CatalogProblem.invalid("Invalid dimension or tolerance.");
        }
    }

    private static boolean validText(String value) {
        return !value.isBlank() && value.codePoints().noneMatch(Character::isISOControl);
    }

    private static long id(Map<String, Object> row, String field) {
        return ((Number) row.get(field)).longValue();
    }

    private static Map<String, Object> one(List<Map<String, Object>> rows) {
        if (rows.isEmpty()) throw CatalogProblem.missing();
        if (rows.size() > 1) throw CatalogProblem.invalid("Source identifies more than one document.");
        return rows.getFirst();
    }

    record Created(long id, String validationStatus) {}
}
