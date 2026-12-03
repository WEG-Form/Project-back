package app.form.catalog;

import org.springframework.data.repository.Repository;

interface EngineeringClaimRepository extends Repository<EngineeringClaim, Long> {
    EngineeringClaim save(EngineeringClaim claim);
}
