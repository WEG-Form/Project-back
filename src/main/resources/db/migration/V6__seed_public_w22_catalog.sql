INSERT INTO data_source (
    source_key, title, document_code, source_url, rights_note, access_level, consulted_on, validation_status
)
VALUES
    ('w22-12218853', 'W22 IR3 Premium — produto 12218853', '12218853',
     'https://www.weg.net/catalog/weg/BR/pt/Motores-El%C3%A9tricos/Trif%C3%A1sico---Baixa-Tens%C3%A3o/Uso-Geral/W22/W22-/W22-IR3-Premium-2-cv-4P-L90S-3F-220-380-440-V-60-Hz-IC411---TFVE---B34D/p/12218853',
     'Official Brazilian product summary. Attributed facts and source link only.', 'PUBLIC', '2026-12-08', 'VERIFIED'),
    ('w22-12217866', 'W22 IR3 Premium — produto 12217866', '12217866',
     'https://www.weg.net/catalog/weg/BR/pt/Motores-El%C3%A9tricos/Trif%C3%A1sico---Baixa-Tens%C3%A3o/Uso-Geral/W22/W22-/W22-IR3-Premium-4-cv-4P-L100L-3F-220-380-440-V-60-Hz-IC411---TFVE---B5D/p/12217866',
     'Official Brazilian product summary. Attributed facts and source link only.', 'PUBLIC', '2026-12-08', 'VERIFIED'),
    ('w22-13692380', 'W22 IR3 Premium — produto 13692380', '13692380',
     'https://www.weg.net/catalog/weg/BR/pt/Motores-El%C3%A9tricos/Trif%C3%A1sico---Baixa-Tens%C3%A3o/Uso-Geral/W22/W22-/W22-IR3-Premium-5-cv-2P-100L-3F-220-380-V-60-Hz-IC411---TFVE---B3D/p/13692380',
     'Official Brazilian product summary. Attributed facts and source link only.', 'PUBLIC', '2026-12-08', 'VERIFIED');

INSERT INTO product_model (code, name_pt, name_en, family_id)
SELECT v.code, v.name, v.name, f.id
FROM product_family f
CROSS JOIN (
    SELECT '12218853' AS code, 'W22 IR3 Premium 2 cv · B34D' AS name
    UNION ALL SELECT '12217866', 'W22 IR3 Premium 4 cv · B5D'
    UNION ALL SELECT '13692380', 'W22 IR3 Premium 5 cv · B3D'
) v
WHERE f.code = 'w22';

INSERT INTO configuration (code, name_pt, name_en, model_id, frame, mounting, frame_group_id)
SELECT m.code, CONCAT(m.name_pt, ' · ', v.frame), CONCAT(m.name_en, ' · ', v.frame),
       m.id, v.frame, v.mounting, g.id
FROM product_model m
JOIN frame_group g ON g.family_id = m.family_id AND g.code = 'w22-63-132'
JOIN (
    SELECT '12218853' AS code, 'L90S' AS frame, 'B34D' AS mounting
    UNION ALL SELECT '12217866', 'L100L', 'B5D'
    UNION ALL SELECT '13692380', '100L', 'B3D'
) v ON v.code = m.code;

-- This is a FORM snapshot key. The public pages do not identify a manufacturer revision.
INSERT INTO configuration_revision (configuration_id, revision, validation_status)
SELECT id, 'catalog-summary-2026-12', 'VERIFIED'
FROM configuration WHERE code IN ('12218853', '12217866', '13692380');

INSERT INTO technical_document (code, data_source_id, configuration_revision_id, kind)
SELECT CONCAT('w22-summary-', c.code), s.id, r.id, 'PRODUCT_SUMMARY'
FROM configuration c
JOIN configuration_revision r ON r.configuration_id = c.id AND r.revision = 'catalog-summary-2026-12'
JOIN data_source s ON s.source_key = CONCAT('w22-', c.code)
WHERE c.code IN ('12218853', '12217866', '13692380');

INSERT INTO evidence (source_id, technical_document_id, locator, consulted_on)
SELECT data_source_id, id, 'Summary of technical characteristics', '2026-12-08'
FROM technical_document
WHERE code IN ('w22-summary-12218853', 'w22-summary-12217866', 'w22-summary-13692380');

INSERT INTO technical_claim (configuration_revision_id, attribute_code, value_text, value_number, unit, validation_status, evidence_id)
SELECT r.id, a.code,
       CASE a.code
           WHEN 'mounting' THEN c.mounting
           WHEN 'protection' THEN 'IP55'
           WHEN 'flange' THEN v.flange
           WHEN 'terminal-box-position' THEN 'esquerda'
           WHEN 'cooling' THEN 'IC411 - TFVE'
           WHEN 'standard' THEN 'ABNT NBR 17094'
       END,
       CASE a.code
           WHEN 'power' THEN v.power_cv
           WHEN 'poles' THEN v.poles
           WHEN 'synchronous-speed' THEN v.speed_rpm
           ELSE a.fixed_number
       END,
       a.unit, 'VERIFIED', e.id
FROM configuration c
JOIN configuration_revision r ON r.configuration_id = c.id AND r.revision = 'catalog-summary-2026-12'
JOIN technical_document d ON d.configuration_revision_id = r.id AND d.code = CONCAT('w22-summary-', c.code)
JOIN evidence e ON e.technical_document_id = d.id AND e.locator = 'Summary of technical characteristics'
JOIN (
    SELECT '12218853' AS code, 2 AS power_cv, 4 AS poles, 1800 AS speed_rpm, 'C-DIN' AS flange, TRUE AS includes_440v
    UNION ALL SELECT '12217866', 4, 4, 1800, 'FF', TRUE
    UNION ALL SELECT '13692380', 5, 2, 3600, 'Sem flange', FALSE
) v ON v.code = c.code
CROSS JOIN (
    SELECT 'power' AS code, 'cv' AS unit, NULL AS fixed_number
    UNION ALL SELECT 'frequency', 'Hz', 60
    UNION ALL SELECT 'poles', 'count', NULL
    UNION ALL SELECT 'synchronous-speed', 'rpm', NULL
    UNION ALL SELECT 'voltage', 'V', 220
    UNION ALL SELECT 'voltage', 'V', 380
    UNION ALL SELECT 'voltage', 'V', 440
    UNION ALL SELECT 'mounting', NULL, NULL
    UNION ALL SELECT 'protection', NULL, NULL
    UNION ALL SELECT 'flange', NULL, NULL
    UNION ALL SELECT 'terminal-box-position', NULL, NULL
    UNION ALL SELECT 'cooling', NULL, NULL
    UNION ALL SELECT 'standard', NULL, NULL
) a
WHERE a.fixed_number IS NULL OR a.fixed_number <> 440 OR v.includes_440v;

-- The poster identifies family concepts. It does not identify orderable part revisions.
INSERT INTO component (code, name_pt, name_en, description_pt, description_en,
                       category_id, family_id, kind, validation_status, evidence_id)
SELECT v.code, v.name_pt, v.name_en, v.description_pt, v.description_en,
       cc.id, f.id, 'CONCEPT', 'VERIFIED', e.id
FROM (
    SELECT 'w22-shaft' AS code, 'Eixo' AS name_pt, 'Shaft' AS name_en,
           'Sustenta o rotor e transmite torque para a carga pela ponta acionada.' AS description_pt,
           'Carries the rotor and transmits torque to the load at the drive end.' AS description_en,
           'electromagnetic-assembly' AS category
    UNION ALL SELECT 'w22-shaft-key', 'Chaveta', 'Shaft key',
           'Encaixa na ranhura do eixo para transmitir torque entre o eixo e o cubo acoplado.',
           'Fits the shaft keyway to transmit torque between the shaft and the coupled hub.', 'fasteners'
    UNION ALL SELECT 'w22-terminal-box-lid', 'Tampa da caixa de ligação', 'Terminal box lid',
           'Fecha a caixa de ligação e protege a área de conexão dos condutores.',
           'Closes the terminal box and covers the conductor connection area.', 'electrical-connection-system'
    UNION ALL SELECT 'w22-drain', 'Dreno', 'Drain',
           'Permite a saída de condensado pelo ponto inferior indicado na vista explodida.',
           'Allows condensate to exit at the lower point shown in the exploded view.', 'sealing-system'
) v
JOIN component_category cc ON cc.code = v.category
JOIN technical_document d ON d.code = 'w22-exploded-poster'
JOIN product_family f ON f.id = d.family_id
JOIN evidence e ON e.technical_document_id = d.id AND e.page = 1;

INSERT INTO visual_callout (code, representation_id, component_id, source_label, validation_status)
SELECT CONCAT(r.code, '-', c.code), r.id, c.id, c.name_pt, 'VERIFIED'
FROM representation_2d r CROSS JOIN component c
WHERE r.code = 'w22-exploded'
  AND c.code IN ('w22-shaft', 'w22-shaft-key', 'w22-terminal-box-lid', 'w22-drain');
