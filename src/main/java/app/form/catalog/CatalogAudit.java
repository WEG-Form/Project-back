package app.form.catalog;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.Table;

@Entity
@Table(name = "catalog_audit")
class CatalogAudit {

    @Id @GeneratedValue(strategy = GenerationType.IDENTITY)
    Long id;

    @Column(nullable = false, length = 128)
    String actor;

    @Column(nullable = false, length = 64)
    String action;

    @Column(name = "target_code", nullable = false, length = 160)
    String targetCode;

    @Column(nullable = false, columnDefinition = "TEXT")
    String details;

    protected CatalogAudit() {}

    CatalogAudit(String actor, String targetCode, long claimId, long evidenceId) {
        this.actor = actor;
        this.targetCode = targetCode;
        action = "CREATE_CLAIM_DRAFT";
        details = "claimId=" + claimId + ", evidenceId=" + evidenceId;
    }
}
