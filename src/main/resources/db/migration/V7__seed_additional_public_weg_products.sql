-- Product identities and claims come from the individual public WEG summaries.
-- Keep paired voltage/frequency ratings together when the source lists both together.
SET @weg_public_motor_index = '[
    {"sku":"13002371","family":"w21xdb","name":"W21Xdb Standard 1.5 cv · B14D","frame":"100L","mounting":"B14D","market":"BR","url":"https://www.weg.net/catalog/weg/BR/pt/p/13002371",
     "specifications": [["power",1.5,"cv"],["frequency",60,"Hz"],["poles",6,"count"],["synchronous-speed",1200,"rpm"],["voltage",220,"V"],["voltage",380,"V"],["protection",null,null,"IP55"],["standard",null,null,"ABNT NBR 17094"],["cooling",null,null,"IC411 - TFVE"]]},
    {"sku":"10291694","family":"w21xdb","name":"W21Xdb Standard 20 cv · B3D","frame":"180M","mounting":"B3D","market":"BR","url":"https://www.weg.net/catalog/weg/BR/pt/Motores-El%C3%A9tricos/Trif%C3%A1sico---Baixa-Tens%C3%A3o/Atmosferas-Explosivas/%C3%80-Prova-de-Explos%C3%A3o-%28Ex-db%29/W21Xdb-/W21-Explos%C3%A3o-Standard-20-cv-6P-180M-3F-220-380-V-60-Hz-IC411---TFVE---B3D/p/10291694",
     "specifications": [["power",20,"cv"],["frequency",60,"Hz"],["poles",6,"count"],["synchronous-speed",1200,"rpm"],["voltage",220,"V"],["voltage",380,"V"],["protection",null,null,"IP55"],["standard",null,null,"ABNT NBR 17094"],["cooling",null,null,"IC411 - TFVE"]]},
    {"sku":"11407136","family":"w21xdb","name":"W21Xdb Standard 25 cv · B3D","frame":"180L","mounting":"B3D","market":"BR","url":"https://www.weg.net/catalog/weg/BR/pt//W21-Explos%C3%A3o-Standard-25-cv-6P-180L-3F-220-380-V-60-Hz-IC411---TFVE---B3D/p/11407136",
     "specifications": [["power",25,"cv"],["frequency",60,"Hz"],["poles",6,"count"],["synchronous-speed",1200,"rpm"],["voltage",220,"V"],["voltage",380,"V"],["protection",null,null,"IP55"],["standard",null,null,"ABNT NBR 17094"],["cooling",null,null,"IC411 - TFVE"]]},
    {"sku":"13002042","family":"w21xdb","name":"W21Xdb Standard 125 cv · B34D","frame":"280S/M","mounting":"B34D","market":"BR","url":"https://www.weg.net/catalog/weg/BR/pt/Motores-El%C3%A9tricos/Trif%C3%A1sico---Baixa-Tens%C3%A3o/Atmosferas-Explosivas/%C3%80-Prova-de-Explos%C3%A3o-%28Ex-db%29/W21Xdb-/W21-Explos%C3%A3o-Standard-125-cv-4P-280S-M-3F-220-380-440-V-60-Hz-IC411---TFVE---B34D/p/13002042",
     "specifications": [["power",125,"cv"],["frequency",60,"Hz"],["poles",4,"count"],["synchronous-speed",1800,"rpm"],["voltage",220,"V"],["voltage",380,"V"],["voltage",440,"V"],["protection",null,null,"IP55"],["standard",null,null,"ABNT NBR 17094"],["cooling",null,null,"IC411 - TFVE"]]},
    {"sku":"13000947","family":"w21xdb","name":"W21Xdb Standard 250 cv · B35D","frame":"315S/M","mounting":"B35D","market":"BR","url":"https://www.weg.net/catalog/weg/BR/pt//W21-Explos%C3%A3o-Standard-250-cv-4P-315S-M-3F-220-380-440-V-60-Hz-IC411---TFVE---B35D/p/13000947",
     "specifications": [["power",250,"cv"],["frequency",60,"Hz"],["poles",4,"count"],["synchronous-speed",1800,"rpm"],["voltage",220,"V"],["voltage",380,"V"],["voltage",440,"V"],["protection",null,null,"IP55"],["standard",null,null,"ABNT NBR 17094"],["cooling",null,null,"IC411 - TFVE"]]},
    {"sku":"18049139","family":"w23-sync","name":"W23 Sync+ IE5 110 kW","frame":"W315S/M","mounting":"B3T","market":"NL","url":"https://www.weg.net/catalog/weg/NL/pt/Motores-El%C3%A9tricos/Motores-NEMA-de-Baixa-Tens%C3%A3o/Trif%C3%A1sico/W23-Sync%2B/W23-SYNC%2B-IE5-110-kW-W315S-M-3F-400-V-3000-RPM-IC411---TEFC---B3T/p/18049139",
     "specifications": [["power",110,"kW"],["synchronous-speed",3000,"rpm"],["voltage",400,"V"],["protection",null,null,"IP55"],["standard",null,null,"IEC 60034-1"],["cooling",null,null,"IC411 - TEFC"]]},
    {"sku":"18051394","family":"w23-sync","name":"W23 Sync+ Ultra 1.1 kW","frame":"80","mounting":"B3T","market":"TR","url":"https://www.weg.net/catalog/weg/TR/pt/Electric-Motors/Low-Voltage-IEC-Motors/Three-Phase/W23-Sync%2BUltra/W23-SYNC%2B-ULTRA-1-1-kW-80-3Ph-400-V-3000-RPM-IC411---TEFC---B3T/p/18051394",
     "specifications": [["power",1.1,"kW"],["synchronous-speed",3000,"rpm"],["voltage",400,"V"],["protection",null,null,"IP55"],["standard",null,null,"IEC 60034-1"],["cooling",null,null,"IC411 - TEFC"]]},
    {"sku":"12981436","family":"w50","name":"W50 800 kW · 50 Hz","frame":"450J/H","mounting":"B3R(E)","market":"ZA","url":"https://www.weg.net/catalog/weg/ZA/pt_PT/Motores-El%C3%A9tricos/Motores-de-Indu%C3%A7%C3%A3o---M%C3%A9dia-Alta-Tens%C3%A3o/Motores-de-Indu%C3%A7%C3%A3o-Trif%C3%A1sico/Motores-IEC/W50---TEFC-%28Ferro-Fundido%29/W50-800-kW-2P-450J-H-3F-3300-V-50-Hz-IC411---TEFC---B3R%28E%29/p/12981436",
     "specifications": [["power",800,"kW"],["frequency",50,"Hz"],["poles",2,"count"],["synchronous-speed",3000,"rpm"],["voltage",3300,"V"],["protection",null,null,"IP55"],["standard",null,null,"IEC 60034-1"],["cooling",null,null,"IC411 - TEFC"]]},
    {"sku":"13008107","family":"w50","name":"W50 900 kW · 60 Hz","frame":"450J/H","mounting":"B3R(E)","market":"ZA","url":"https://www.weg.net/catalog/weg/ZA/pt_PT/Motores-El%C3%A9tricos/Motores-de-Indu%C3%A7%C3%A3o---M%C3%A9dia-Alta-Tens%C3%A3o/Motores-de-Indu%C3%A7%C3%A3o-Trif%C3%A1sico/Motores-IEC/W50---TEFC-%28Ferro-Fundido%29/W50-900-kW-6P-450J-H-3F-3300-V-60-Hz-IC411---TEFC---B3R%28E%29/p/13008107",
     "specifications": [["power",900,"kW"],["frequency",60,"Hz"],["poles",6,"count"],["synchronous-speed",1200,"rpm"],["voltage",3300,"V"],["protection",null,null,"IP55"],["standard",null,null,"IEC 60034-1"],["cooling",null,null,"IC411 - TEFC"]]},
    {"sku":"16174907","family":"w60","name":"W60 IC611 1100 kW","frame":"400G/F","mounting":"B3R(E)","market":"ES","url":"https://www.weg.net/catalog/weg/ES/pt/Motores-El%C3%A9tricos/Motores-de-Indu%C3%A7%C3%A3o---M%C3%A9dia-Alta-Tens%C3%A3o/Motores-de-Indu%C3%A7%C3%A3o-Trif%C3%A1sico/Motores-IEC/Linha-W60/W60-IC611/W60-1100-kW-2P-400G-F-3F-4160-V-60-Hz---B3R%28E%29/p/16174907",
     "specifications": [["power",1100,"kW"],["frequency",60,"Hz"],["poles",2,"count"],["synchronous-speed",3600,"rpm"],["voltage",4160,"V"],["protection",null,null,"IP55"],["standard",null,null,"IEC 60034-1"],["cooling",null,null,"IC611"]]},
    {"sku":"16166691","family":"w60","name":"W60 WPII 1000 HP","frame":"5010/11","mounting":"F-1","market":"US","url":"https://www.weg.net/catalog/weg/US/pt/Motores-El%C3%A9tricos/Motores-de-Indu%C3%A7%C3%A3o-de-Grande-Porte/WPII/W60-1000-HP-2P-5010-11-3F-4160-V-60-Hz---Com-p%C3%A9s/p/16166691",
     "specifications": [["power",1000,"HP"],["frequency",60,"Hz"],["poles",2,"count"],["synchronous-speed",3600,"rpm"],["voltage",4160,"V"],["protection",null,null,"IP24"],["standard",null,null,"NEMA MG-1"]]},
    {"sku":"12808933","family":"w01","name":"W01 Rolled Steel 0.25 HP","frame":"56","mounting":"F-1","market":"US","url":"https://www.weg.net/catalog/weg/US/pt/Motores-El%C3%A9tricos/Motores-de-Indu%C3%A7%C3%A3o---NEMA/Uso-Geral-/ODP-Rolled-Steel/W01-Rolled-Steel/ROLLED-STEEL-Premium-Efficiency-0-25-HP-4P-56-3F-208-230-460-190-220-380-415-V-60-Hz-IC01---ODP---Com-p%C3%A9s/p/12808933",
     "specifications": [["power",0.25,"HP"],["poles",4,"count"],["standard",null,null,"NEMA MG-1"],["cooling",null,null,"IC01 - ODP"],["supply-rating",null,null,"208–230/460 V (60 Hz) · 190–220/380–415 V (50 Hz)"]]},
    {"sku":"14796992","family":"w01","name":"W01 Rolled Steel 0.5 HP","frame":"56","mounting":"F-1","market":"US","url":"https://www.weg.net/catalog/weg/US/pt/Motores-El%C3%A9tricos/Motores-de-Indu%C3%A7%C3%A3o---NEMA/Uso-Geral-/TEAO-TEFC-Chapa-de-A%C3%A7o/W01-Rolled-Steel/ROLLED-STEEL-Standard-Efficiency-0-5-HP-6P-56-3F-208-230-460-190-220-380-415-V-60-Hz-IC411---TEFC---Com-p%C3%A9s/p/14796992",
     "specifications": [["power",0.5,"HP"],["poles",6,"count"],["protection",null,null,"IP55"],["standard",null,null,"NEMA MG-1"],["cooling",null,null,"IC411 - TEFC"],["supply-rating",null,null,"208–230/460 V (60 Hz) · 190–220/380–415 V (50 Hz)"]]},
    {"sku":"12674982","family":"w01","name":"W01 Rolled Steel 2 HP","frame":"143/5T","mounting":"F-1","market":"US","url":"https://www.weg.net/catalog/weg/US/pt/Motores-El%C3%A9tricos/Motores-de-Indu%C3%A7%C3%A3o---NEMA/Bombas/Com-anel-de-aterramento-AEGIS%C2%AE/TEFC/W01-Rolled-Steel/ROLLED-STEEL-NEMA-Premium-Efficiency-2-HP-4P-143-5T-3F-230-460-190-220-380-415-V-60-Hz-IC411---TEFC---Com-p%C3%A9s/p/12674982",
     "specifications": [["power",2,"HP"],["poles",4,"count"],["protection",null,null,"IP55"],["standard",null,null,"NEMA MG-1"],["cooling",null,null,"IC411 - TEFC"],["supply-rating",null,null,"230/460 V (60 Hz) · 190–220/380–415 V (50 Hz)"]]},
    {"sku":"17731915","family":"shark","name":"Shark NEMA Premium 15 HP","frame":"254TC","mounting":"F-1","market":"US","url":"https://www.weg.net/catalog/weg/US/pt/Electric-Motors/AC-Motors---NEMA/Washdown/Shark/Shark-NEMA-Premium-Efficiency-15-HP-2-254TC-230-460-V-60-Hz-TEFC-Foot-mounted/p/17731915",
     "specifications": [["power",15,"HP"],["frequency",60,"Hz"],["poles",2,"count"],["synchronous-speed",3600,"rpm"],["voltage",230,"V"],["voltage",460,"V"],["protection",null,null,"IP56"],["standard",null,null,"NEMA MG-1"],["cooling",null,null,"TEFC"]]},
    {"sku":"17732059","family":"shark","name":"Shark NEMA Premium 20 HP","frame":"256TC","mounting":"F-1","market":"US","url":"https://www.weg.net/catalog/weg/US/pt/Motores-El%C3%A9tricos/Motores-de-Indu%C3%A7%C3%A3o---NEMA/Washdown/Shark/Shark-NEMA-Premium-Efficiency-20-HP-2-256TC-230-460-V-60-Hz-TEFC-Com-p%C3%A9s/p/17732059",
     "specifications": [["power",20,"HP"],["frequency",60,"Hz"],["poles",2,"count"],["synchronous-speed",3600,"rpm"],["voltage",230,"V"],["voltage",460,"V"],["protection",null,null,"IP56"],["standard",null,null,"NEMA MG-1"],["cooling",null,null,"TEFC"]]},
    {"sku":"13010364","family":"w22-motofreio","name":"W22 Motofreio IR3 Premium 10 cv","frame":"132S","mounting":"B5D","market":"BR","url":"https://www.weg.net/catalog/weg/BR/pt/Motores-El%C3%A9tricos/Trif%C3%A1sico---Baixa-Tens%C3%A3o/Uso-Geral/W22-Motofreio/W22-Motofreio/W22-Motofreio-IR3-Premium-10-cv-2P-132S-3F-220-380-V-60-Hz-IC411---TFVE---B5D/p/13010364",
     "specifications": [["power",10,"cv"],["frequency",60,"Hz"],["poles",2,"count"],["synchronous-speed",3600,"rpm"],["voltage",220,"V"],["voltage",380,"V"],["protection",null,null,"IP55"],["standard",null,null,"ABNT NBR 17094"],["cooling",null,null,"IC411 - TFVE"]]}
]';

INSERT INTO product_family (code, name_pt, name_en, category_id)
SELECT f.code, f.name_pt, f.name_en, c.id
FROM product_category c
CROSS JOIN (
    SELECT 'w21xdb' AS code, 'W21Xdb' AS name_pt, 'W21Xdb' AS name_en
    UNION ALL SELECT 'w23-sync', 'W23 Sync+', 'W23 Sync+'
    UNION ALL SELECT 'w50', 'W50', 'W50'
    UNION ALL SELECT 'w60', 'W60', 'W60'
    UNION ALL SELECT 'w01', 'W01 Rolled Steel', 'W01 Rolled Steel'
    UNION ALL SELECT 'shark', 'Shark', 'Shark'
    UNION ALL SELECT 'w22-motofreio', 'W22 Motofreio', 'W22 Brake Motor'
) f
WHERE c.code = 'electric-motors';

INSERT INTO data_source (
    source_key, title, document_code, source_url, rights_note, access_level, consulted_on, validation_status
)
SELECT CONCAT('weg-sku-', p.sku), p.name, p.sku, p.url,
       CONCAT('Official WEG product summary for market ', p.market, '. Attributed facts and source link only.'),
       'PUBLIC', '2026-12-08', 'VERIFIED'
FROM JSON_TABLE(@weg_public_motor_index, '$[*]' COLUMNS (
    sku VARCHAR(16) PATH '$.sku',
    name VARCHAR(160) PATH '$.name',
    url VARCHAR(2048) PATH '$.url',
    market VARCHAR(8) PATH '$.market'
)) p;

INSERT INTO product_model (code, name_pt, name_en, family_id)
SELECT p.sku, p.name, p.name, f.id
FROM JSON_TABLE(@weg_public_motor_index, '$[*]' COLUMNS (
    sku VARCHAR(16) PATH '$.sku',
    family VARCHAR(64) PATH '$.family',
    name VARCHAR(160) PATH '$.name'
)) p
JOIN product_family f ON f.code = p.family;

INSERT INTO configuration (code, name_pt, name_en, model_id, frame, mounting)
SELECT p.sku, CONCAT(m.name_pt, ' · ', p.frame), CONCAT(m.name_en, ' · ', p.frame),
       m.id, p.frame, p.mounting
FROM JSON_TABLE(@weg_public_motor_index, '$[*]' COLUMNS (
    sku VARCHAR(16) PATH '$.sku',
    frame VARCHAR(64) PATH '$.frame',
    mounting VARCHAR(64) PATH '$.mounting'
)) p
JOIN product_model m ON m.code = p.sku;

-- The snapshot revision reflects the date of consultation, not an OEM drawing revision.
INSERT INTO configuration_revision (configuration_id, revision, validation_status)
SELECT c.id, 'catalog-summary-2026-12', 'VERIFIED'
FROM configuration c
JOIN data_source s ON s.source_key = CONCAT('weg-sku-', c.code);

INSERT INTO technical_document (code, data_source_id, configuration_revision_id, kind)
SELECT CONCAT('weg-summary-', c.code), s.id, r.id, 'PRODUCT_SUMMARY'
FROM configuration c
JOIN configuration_revision r ON r.configuration_id = c.id AND r.revision = 'catalog-summary-2026-12'
JOIN data_source s ON s.source_key = CONCAT('weg-sku-', c.code);

INSERT INTO evidence (source_id, technical_document_id, locator, consulted_on)
SELECT d.data_source_id, d.id, 'Summary of technical characteristics', '2026-12-08'
FROM technical_document d
JOIN data_source s ON s.id = d.data_source_id AND s.source_key LIKE 'weg-sku-%';

INSERT INTO attribute_definition (code, name_pt, name_en, kind, value_type)
VALUES ('supply-rating', 'Tensão por frequência', 'Voltage by frequency', 'TECHNICAL', 'TEXT');

INSERT INTO attribute_unit (attribute_code, unit) VALUES ('power', 'HP');

INSERT INTO technical_claim (configuration_revision_id, attribute_code, value_text, value_number, unit,
                             validation_status, evidence_id)
SELECT r.id, p.attribute_code, p.value_text, p.value_number, p.unit, 'VERIFIED', e.id
FROM JSON_TABLE(@weg_public_motor_index, '$[*]' COLUMNS (
    sku VARCHAR(16) PATH '$.sku',
    NESTED PATH '$.specifications[*]' COLUMNS (
        attribute_code VARCHAR(64) PATH '$[0]',
        value_number DECIMAL(20,8) PATH '$[1]',
        unit VARCHAR(24) PATH '$[2]',
        value_text VARCHAR(300) PATH '$[3]'
    )
)) p
JOIN configuration c ON c.code = p.sku
JOIN configuration_revision r ON r.configuration_id = c.id AND r.revision = 'catalog-summary-2026-12'
JOIN technical_document d ON d.configuration_revision_id = r.id AND d.code = CONCAT('weg-summary-', c.code)
JOIN evidence e ON e.technical_document_id = d.id AND e.locator = 'Summary of technical characteristics';

SET @weg_public_motor_index = NULL;
