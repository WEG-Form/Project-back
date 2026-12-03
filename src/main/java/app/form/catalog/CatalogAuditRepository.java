package app.form.catalog;

import org.springframework.data.repository.Repository;

interface CatalogAuditRepository extends Repository<CatalogAudit, Long> {
    CatalogAudit save(CatalogAudit entry);
}
