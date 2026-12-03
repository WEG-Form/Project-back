package app.form.catalog;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.Table;
import java.math.BigDecimal;

@Entity
@Table(name = "technical_claim")
class EngineeringClaim {

    @Id @GeneratedValue(strategy = GenerationType.IDENTITY)
    Long id;

    @Column(name = "configuration_revision_id")
    Long configurationRevisionId;

    @Column(name = "attribute_code", nullable = false, length = 64)
    String attributeCode;

    @Column(name = "value_text", length = 300)
    String valueText;

    @Column(name = "value_number", precision = 20, scale = 8)
    BigDecimal valueNumber;

    @Column(length = 24)
    String unit;

    @Column(name = "tolerance_minus", precision = 20, scale = 8)
    BigDecimal toleranceMinus;

    @Column(name = "tolerance_plus", precision = 20, scale = 8)
    BigDecimal tolerancePlus;

    @Column(name = "validation_status", nullable = false, length = 20)
    String validationStatus;

    @Column(name = "evidence_id")
    Long evidenceId;

    protected EngineeringClaim() {}

    EngineeringClaim(long configurationRevisionId, long evidenceId, ClaimDraft draft) {
        this.configurationRevisionId = configurationRevisionId;
        this.evidenceId = evidenceId;
        attributeCode = draft.attribute();
        valueText = draft.valueText();
        valueNumber = draft.valueNumber();
        unit = draft.unit();
        toleranceMinus = draft.toleranceMinus();
        tolerancePlus = draft.tolerancePlus();
        validationStatus = "PENDING_REVIEW";
    }
}
