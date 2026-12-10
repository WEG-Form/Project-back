-- Installation characteristics verified against individual WEG product summaries.
-- Preserve the distinction between support method and the mounting arrangement code.
INSERT INTO attribute_definition (code, name_pt, name_en, kind, value_type)
VALUES ('mounting-method', 'Fixação', 'Mounting method', 'TECHNICAL', 'TEXT');

INSERT INTO technical_claim (
    configuration_revision_id, attribute_code, value_text, validation_status, evidence_id
)
SELECT d.configuration_revision_id, fields.attribute_code,
       CASE fields.attribute_code
           WHEN 'mounting-method' THEN 'foot-mounted'
           WHEN 'flange' THEN item.flange
           WHEN 'terminal-box-position' THEN item.terminal_box
       END,
       'VERIFIED', e.id
FROM (
    SELECT '11407136' AS sku, 'no-flange' AS flange, 'left' AS terminal_box
    UNION ALL SELECT '13000947', 'FF', 'left'
    UNION ALL SELECT '18049139', 'no-flange', 'top'
    UNION ALL SELECT '18051394', 'no-flange', 'top'
    UNION ALL SELECT '17731915', 'C', 'left'
    UNION ALL SELECT '16771964', 'no-flange', 'top'
    UNION ALL SELECT '14943531', 'C', 'without-terminal-box'
) item
JOIN technical_document d ON d.code = CONCAT('weg-summary-', item.sku)
JOIN evidence e ON e.technical_document_id = d.id
CROSS JOIN (
    SELECT 'mounting-method' AS attribute_code
    UNION ALL SELECT 'flange'
    UNION ALL SELECT 'terminal-box-position'
) fields
WHERE NOT EXISTS (
    SELECT 1 FROM technical_claim present
    WHERE present.configuration_revision_id = d.configuration_revision_id
      AND present.attribute_code = fields.attribute_code
);

INSERT INTO technical_claim (
    configuration_revision_id, attribute_code, value_text, validation_status, evidence_id
)
SELECT d.configuration_revision_id, 'efficiency-class', 'IE1', 'VERIFIED', e.id
FROM technical_document d
JOIN evidence e ON e.technical_document_id = d.id
WHERE d.code = 'weg-summary-16771964';
