package app.form.catalog;

import org.springframework.data.repository.Repository;

interface ClaimEvidenceRepository extends Repository<ClaimEvidence, Long> {
    ClaimEvidence save(ClaimEvidence evidence);
}
