package app.form.catalog;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.Table;
import java.time.LocalDate;

@Entity
@Table(name = "evidence")
class ClaimEvidence {

    @Id @GeneratedValue(strategy = GenerationType.IDENTITY)
    Long id;

    @Column(name = "source_id", nullable = false)
    Long sourceId;

    @Column(name = "technical_document_id")
    Long documentId;

    Short page;

    @Column(length = 240)
    String locator;

    @Column(name = "consulted_on", nullable = false)
    LocalDate consultedOn;

    protected ClaimEvidence() {}

    ClaimEvidence(long sourceId, long documentId, Integer page, String locator, LocalDate consultedOn) {
        this.sourceId = sourceId;
        this.documentId = documentId;
        this.page = page == null ? null : page.shortValue();
        this.locator = locator;
        this.consultedOn = consultedOn;
    }
}
