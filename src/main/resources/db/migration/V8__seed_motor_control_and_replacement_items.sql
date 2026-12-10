INSERT INTO product_category (code, name_pt, name_en)
VALUES ('industrial-automation', 'Automação industrial', 'Industrial automation');

INSERT INTO product_family (code, name_pt, name_en, category_id)
SELECT f.code, f.name_pt, f.name_en, c.id
FROM (
    SELECT 'w12' AS code, 'W12' AS name_pt, 'W12' AS name_en, 'electric-motors' AS category
    UNION ALL SELECT 'jet-pump-c', 'Jet Pump tipo C', 'Jet Pump C type', 'electric-motors'
    UNION ALL SELECT 'csw', 'CSW · Comando e sinalização', 'CSW · Pilot devices', 'industrial-automation'
) f JOIN product_category c ON c.code = f.category;

INSERT INTO data_source (source_key, title, document_code, source_url, rights_note, access_level, consulted_on, validation_status)
VALUES
    ('weg-sku-16771964', 'WEG W12 IE1 · 16771964', '16771964',
     'https://www.weg.net/catalog/weg/CL/es/W12/W12-IE1-0-25-HP-4P-W63-3F-220-380-V-50-Hz-IC411---TEFC---B3T/p/16771964',
     'WEG Chile product summary. Attributed catalog facts.', 'PUBLIC', '2026-12-10', 'VERIFIED'),
    ('weg-sku-14943531', 'WEG Jet Pump C type · 14943531', '14943531',
     'https://www.weg.net/catalog/weg/BR/en/Electric-Motors/Single-Phase/Pumps/Jet-Pump-IP21/Jet-Pump-C-type-%28Key%29/PUMP-FILTER-Jet-Pump---C-type-Permanent-Capacitor-1-5-cv-2P-W56C-1Ph-110-127-220-254-110-220-V-60-Hz-IC01---ODP---Foot-mounted/p/14943531',
     'WEG Brazil product summary. Attributed catalog facts.', 'PUBLIC', '2026-12-10', 'VERIFIED'),
    ('weg-csw-50009820', 'WEG CSW · Comando e sinalização', '50009820',
     'https://static.weg.net/medias/downloadcenter/h5a/h37/WEG-comando-e-sinalizacao-CSW-50009820-catalogo-pt.pdf',
     'WEG Brazil catalog. Attributed product codes and characteristics.', 'PUBLIC', '2026-12-10', 'VERIFIED'),
    ('weg-us100-parts', 'WEG US100 · Drives, parts and modifications', 'US100',
     'https://static.weg.net/medias/downloadcenter/h1e/h9a/US100-Standard-Catalog-Drives-Parts-and-Modifications.pdf',
     'WEG US catalog. Attributed replacement part references.', 'PUBLIC', '2026-12-10', 'VERIFIED');

SET @products_v8 = '[
    {"sku":"16771964","family":"w12","pt":"W12 IE1 trifásico · 0,25 HP","en":"W12 IE1 three-phase · 0.25 HP","frame":"W63","mount":"B3T","source":"weg-sku-16771964","locator":"Product 16771964, technical summary",
     "claims":[["power",0.25,"HP"],["phases",3,"count"],["poles",4,"count"],["voltage",220,"V"],["voltage",380,"V"],["frequency",50,"Hz"],["synchronous-speed",1500,"rpm"],["protection",null,null,"IP55"],["cooling",null,null,"IC411 - TEFC"],["mounting",null,null,"B3T"],["standard",null,null,"IEC 60034-1"]]},
    {"sku":"14943531","family":"jet-pump-c","pt":"Jet Pump tipo C monofásico · capacitor permanente · 1,5 cv","en":"Jet Pump C type single-phase · permanent capacitor · 1.5 cv","frame":"W56C","mount":"F-1/B34R(D)","source":"weg-sku-14943531","locator":"Product 14943531, technical summary",
     "claims":[["power",1.5,"cv"],["phases",1,"count"],["poles",2,"count"],["supply-rating",null,null,"110–127/220–254//110/220 V (60 Hz)"],["frequency",60,"Hz"],["synchronous-speed",3600,"rpm"],["protection",null,null,"IP21"],["cooling",null,null,"IC01 - ODP"],["mounting",null,null,"F-1/B34R(D)"],["flange",null,null,"C"],["standard",null,null,"ABNT NBR 17094"]]},
    {"sku":"12930830","family":"csw","pt":"Sinaleiro modular verde · CSW-SD2-FE26-3VF","en":"Green modular pilot light · CSW-SD2-FE26-3VF","source":"weg-csw-50009820","page":45,"locator":"Modular pilot lights with LED blocks, row 12930830",
     "claims":[["product-reference",null,null,"CSW-SD2-FE26-3VF"],["voltage",24,"V"],["supply-type",null,null,"AC/DC"]]},
    {"sku":"12891184","family":"csw","pt":"Bloco de contato 1NA · BC10F-CSW","en":"1 NO contact block · BC10F-CSW","source":"weg-csw-50009820","page":34,"locator":"Flange-mounted accessories, row 12891184",
     "claims":[["product-reference",null,null,"BC10F-CSW"],["normally-open-contacts",1,"count"]]}
]';

INSERT INTO product_model (code, family_id, name_pt, name_en)
SELECT p.sku, f.id, p.name_pt, p.name_en
FROM JSON_TABLE(@products_v8, '$[*]' COLUMNS (
    sku VARCHAR(64) PATH '$.sku', family VARCHAR(64) PATH '$.family',
    name_pt VARCHAR(160) PATH '$.pt', name_en VARCHAR(160) PATH '$.en'
)) p JOIN product_family f ON f.code = p.family;

INSERT INTO configuration (code, model_id, name_pt, name_en, frame, mounting)
SELECT m.code, m.id, m.name_pt, m.name_en, p.frame, p.mounting
FROM JSON_TABLE(@products_v8, '$[*]' COLUMNS (
    sku VARCHAR(64) PATH '$.sku', frame VARCHAR(32) PATH '$.frame', mounting VARCHAR(32) PATH '$.mount'
)) p JOIN product_model m ON m.code = p.sku;

INSERT INTO configuration_revision (configuration_id, revision, validation_status)
SELECT c.id, 'catalog-summary-2026-12', 'VERIFIED'
FROM JSON_TABLE(@products_v8, '$[*]' COLUMNS (sku VARCHAR(64) PATH '$.sku')) p
JOIN configuration c ON c.code = p.sku;

INSERT INTO technical_document (code, data_source_id, configuration_revision_id, kind)
SELECT CONCAT('weg-summary-', p.sku), s.id, r.id, 'PRODUCT_SUMMARY'
FROM JSON_TABLE(@products_v8, '$[*]' COLUMNS (
    sku VARCHAR(64) PATH '$.sku', source_key VARCHAR(64) PATH '$.source'
)) p JOIN data_source s ON s.source_key = p.source_key
JOIN configuration c ON c.code = p.sku
JOIN configuration_revision r ON r.configuration_id = c.id AND r.revision = 'catalog-summary-2026-12';

INSERT INTO evidence (source_id, technical_document_id, page, locator, consulted_on)
SELECT d.data_source_id, d.id, p.source_page, p.locator, '2026-12-10'
FROM JSON_TABLE(@products_v8, '$[*]' COLUMNS (
    sku VARCHAR(64) PATH '$.sku', source_page INT PATH '$.page', locator VARCHAR(240) PATH '$.locator'
)) p JOIN technical_document d ON d.code = CONCAT('weg-summary-', p.sku);

INSERT INTO attribute_definition (code, name_pt, name_en, kind, value_type)
VALUES ('phases', 'Número de fases', 'Number of phases', 'TECHNICAL', 'NUMERIC'),
       ('product-reference', 'Referência comercial', 'Catalog reference', 'TECHNICAL', 'TEXT'),
       ('supply-type', 'Tipo de alimentação', 'Supply type', 'TECHNICAL', 'TEXT'),
       ('normally-open-contacts', 'Contatos normalmente abertos', 'Normally open contacts', 'TECHNICAL', 'NUMERIC'),
       ('frame-designation', 'Designação de carcaça', 'Frame designation', 'TECHNICAL', 'TEXT');

INSERT INTO attribute_unit (attribute_code, unit) VALUES ('phases', 'count'), ('normally-open-contacts', 'count');

INSERT INTO technical_claim (configuration_revision_id, attribute_code, value_text, value_number, unit, validation_status, evidence_id)
SELECT d.configuration_revision_id, p.attribute_code, p.value_text, p.value_number, p.unit, 'VERIFIED', e.id
FROM JSON_TABLE(@products_v8, '$[*]' COLUMNS (
    sku VARCHAR(64) PATH '$.sku', NESTED PATH '$.claims[*]' COLUMNS (
        attribute_code VARCHAR(64) PATH '$[0]', value_number DECIMAL(20,8) PATH '$[1]',
        unit VARCHAR(24) PATH '$[2]', value_text VARCHAR(300) PATH '$[3]'
    )
)) p JOIN technical_document d ON d.code = CONCAT('weg-summary-', p.sku)
JOIN evidence e ON e.technical_document_id = d.id;

SET @products_v8 = NULL;

INSERT INTO technical_document (code, data_source_id, family_id, kind)
SELECT 'weg-us100-w22-cooling', s.id, f.id, 'PARTS_CATALOG'
FROM data_source s
JOIN product_family f ON f.code = 'w22'
WHERE s.document_code = 'US100';

INSERT INTO evidence (source_id, technical_document_id, page, locator, consulted_on)
SELECT d.data_source_id, d.id, p.source_page, p.locator, '2026-12-10'
FROM technical_document d CROSS JOIN (
    SELECT 113 AS source_page, 'W22 plastic fans, IEC 63, FAN-E63' AS locator
    UNION ALL SELECT 118, 'W22 fan covers, IEC 63, FCO-E63'
) p WHERE d.code = 'weg-us100-w22-cooling';

INSERT INTO component (code, name_pt, name_en, description_pt, description_en,
                       category_id, family_id, kind, part_number, validation_status, evidence_id)
SELECT p.part_number, p.name_pt, p.name_en, p.description_pt, p.description_en,
       cc.id, d.family_id, 'PART', p.part_number, 'VERIFIED', e.id
FROM (
    SELECT 'FAN-E63' AS part_number, 113 AS source_page,
           'Ventilador plástico W22 · IEC 63' AS name_pt, 'W22 plastic cooling fan · IEC 63' AS name_en,
           'Ventilador de reposição listado no catálogo WEG dos EUA para a carcaça IEC 63.' AS description_pt,
           'Replacement cooling fan listed in the WEG US catalog for IEC frame 63.' AS description_en
    UNION ALL SELECT 'FCO-E63', 118, 'Tampa defletora W22 · IEC 63', 'W22 fan cover · IEC 63',
           'Proteção do ventilador listada no catálogo WEG dos EUA para a carcaça IEC 63.',
           'Fan cover listed in the WEG US catalog for IEC frame 63.'
) p JOIN technical_document d ON d.code = 'weg-us100-w22-cooling'
JOIN evidence e ON e.technical_document_id = d.id AND e.page = p.source_page
JOIN component_category cc ON cc.code = 'cooling-system';

INSERT INTO component_alias (component_id, locale, name)
SELECT c.id, a.locale, a.alias_name FROM (
    SELECT 'FAN-E63' AS part_number, 'pt-BR' AS locale, 'Ventoinha plástica' AS alias_name
    UNION ALL SELECT 'FAN-E63', 'en-US', 'Replacement fan'
    UNION ALL SELECT 'FCO-E63', 'pt-BR', 'Proteção do ventilador'
    UNION ALL SELECT 'FCO-E63', 'en-US', 'Fan guard'
) a JOIN component c ON c.code = a.part_number;

INSERT INTO technical_claim (component_id, attribute_code, value_text, validation_status, evidence_id)
SELECT c.id, 'frame-designation', 'IEC 63', 'VERIFIED', c.evidence_id
FROM component c WHERE c.code IN ('FAN-E63', 'FCO-E63');
