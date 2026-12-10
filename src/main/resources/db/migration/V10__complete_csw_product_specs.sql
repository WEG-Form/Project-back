-- Official WEG CSW catalog 50009820, pages 34 and 45.
INSERT INTO attribute_definition (code, name_pt, name_en, kind, value_type)
VALUES ('product-mass', 'Massa unitária', 'Unit mass', 'TECHNICAL', 'NUMERIC'),
       ('compatible-flange-reference', 'Flanges indicadas no catálogo', 'Flanges listed in the catalog', 'TECHNICAL', 'TEXT'),
       ('terminal-markings', 'Identificação dos terminais', 'Terminal markings', 'TECHNICAL', 'TEXT'),
       ('mounting-hole-diameter', 'Diâmetro de montagem no painel', 'Panel mounting diameter', 'DIMENSIONAL', 'NUMERIC');

INSERT INTO attribute_unit (attribute_code, unit)
VALUES ('product-mass', 'kg'), ('mounting-hole-diameter', 'mm');

INSERT INTO technical_claim (
    configuration_revision_id, attribute_code, value_text, value_number, unit, validation_status, evidence_id
)
SELECT d.configuration_revision_id, item.attribute_code, item.value_text, item.value_number, item.unit, 'VERIFIED', e.id
FROM (
    SELECT '12891184' AS sku, 'product-mass' AS attribute_code, NULL AS value_text, 0.015 AS value_number, 'kg' AS unit
    UNION ALL SELECT '12891184', 'compatible-flange-reference', 'AF3F / AF5F', NULL, NULL
    UNION ALL SELECT '12891184', 'terminal-markings', '3–4', NULL, NULL
    UNION ALL SELECT '12930830', 'product-mass', NULL, 0.039, 'kg'
    UNION ALL SELECT '12930830', 'protection', 'IP66', NULL, NULL
) item
JOIN technical_document d ON d.code = CONCAT('weg-summary-', item.sku)
JOIN evidence e ON e.technical_document_id = d.id;

INSERT INTO technical_claim (
    configuration_revision_id, attribute_code, value_number, unit, validation_status, evidence_id
)
SELECT d.configuration_revision_id, 'mounting-hole-diameter', 22, 'mm', 'VERIFIED', e.id
FROM technical_document d
JOIN evidence e ON e.technical_document_id = d.id
WHERE d.code = 'weg-summary-12930830';
