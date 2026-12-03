INSERT INTO product_category (code, name_pt, name_en)
VALUES ('electric-motors', 'Motores elétricos', 'Electric motors');

INSERT INTO product_family (code, name_pt, name_en, category_id)
SELECT f.code, f.name_pt, f.name_en, c.id
FROM product_category c
CROSS JOIN (
    SELECT 'w22' AS code, 'W22' AS name_pt, 'W22' AS name_en
    UNION ALL SELECT 'o-5', 'O.5', 'O.5'
    UNION ALL SELECT 'ep02', 'EP02', 'EP02'
    UNION ALL SELECT 'o-g5', 'O.G5', 'O.G5'
) f
WHERE c.code = 'electric-motors';

INSERT INTO product_model (code, name_pt, name_en, family_id)
SELECT '12218852', 'W22 IR3 Premium', 'W22 IR3 Premium', id
FROM product_family WHERE code = 'w22';

INSERT INTO frame_group (code, name_pt, name_en, family_id, frame_min, frame_max)
SELECT f.code, f.name_pt, f.name_en, p.id, f.frame_min, f.frame_max
FROM product_family p
CROSS JOIN (
    SELECT 'w22-63-132' AS code, 'Carcaças 63–132' AS name_pt, 'Frames 63–132' AS name_en, 63 AS frame_min, 132 AS frame_max
    UNION ALL SELECT 'w22-160-200', 'Carcaças 160–200', 'Frames 160–200', 160, 200
    UNION ALL SELECT 'w22-225-355', 'Carcaças 225–355', 'Frames 225–355', 225, 355
) f
WHERE p.code = 'w22';

INSERT INTO configuration (code, name_pt, name_en, model_id, frame, mounting, frame_group_id)
SELECT '12218852', 'W22 IR3 Premium L90L B34D', 'W22 IR3 Premium L90L B34D', m.id, 'L90L', 'B34D', g.id
FROM product_model m JOIN frame_group g ON g.family_id = m.family_id AND g.code = 'w22-63-132'
WHERE m.code = '12218852';

-- This is a local snapshot key. The public summary carries no manufacturer revision.
INSERT INTO configuration_revision (configuration_id, revision, validation_status)
SELECT id, 'catalog-summary', 'VERIFIED' FROM configuration WHERE code = '12218852';

INSERT INTO data_source (
    source_key, title, document_code, revision, source_url, rights_note, published_on,
    access_level, consulted_on, url_document_code, validation_status
)
VALUES
    ('w22-br', 'Catálogo W22 trifásico de baixa tensão — Brasil', 'MKT_WMO_TEXT_IMAGE_BR_MT_3PHASE_LV_TEFC_W22', NULL,
     'https://www.weg.net/catalog/weg/BR/pt/Motores-El%C3%A9tricos/Trif%C3%A1sico---Baixa-Tens%C3%A3o/Uso-Geral/W22/W22-/W22/p/MKT_WMO_TEXT_IMAGE_BR_MT_3PHASE_LV_TEFC_W22',
     'Official family entry point. Direct access returned HTTP 403 during consultation.', NULL,
     'PUBLIC', '2026-12-01', NULL, 'PENDING_REVIEW'),
    ('w22-12218852', 'W22 IR3 Premium — produto 12218852', '12218852', NULL,
     'https://www.weg.net/catalog/weg/BR/pt/Motores-El%C3%A9tricos/Trif%C3%A1sico---Baixa-Tens%C3%A3o/Uso-Geral/W22/W22-/W22-IR3-Premium-3-cv-4P-L90L-3F-220-380-440-V-60-Hz-IC411---TFVE---B34D/p/12218852',
     'Indexed official product summary. Published revision and controlled product documents are unknown. Attributed facts and source link only.', NULL,
     'PUBLIC', '2026-12-01', NULL, 'VERIFIED'),
    ('w22-cat', 'Motor Elétrico Trifásico W22', '50023622', '36',
     'https://static.weg.net/medias/downloadcenter/h89/h3f/WEG-w22-motor-trifasico-50025536-brochure-portuguese-web.pdf',
     'Printed identification verified on page 52 (07/2020). URL filename identifies 50025536. Confirm the controlled issue with WEG. Source link and attributed facts only; visual reuse requires approval.', NULL,
     'PUBLIC', '2026-12-01', '50025536', 'VERIFIED'),
    ('w22-exp', 'Motor Trifásico W22 IP55', '50009253', '06',
     'https://static.weg.net/medias/downloadcenter/he2/hd3/WEG-vista-explodida-do-motor-trifasico-w22-premium-efficiency-ie3-50009253-banner-portuguese-web.pdf',
     'General family visual reference (03/2021). Source link only; visual reuse requires approval.', NULL,
     'PUBLIC', '2026-12-01', NULL, 'VERIFIED'),
    ('w22-iom', 'Manual Geral de Instalação, Operação e Manutenção — Motores Elétricos', '50033244', '43',
     'https://static.weg.net/medias/downloadcenter/ha6/h39/WEG-WMO-safe-area-50033244-manual-pt-en-es.pdf',
     'General safe-area motor guidance. Printed issue 04/2026. Confirm applicability for the supplied motor.', NULL,
     'PUBLIC', '2026-12-01', NULL, 'VERIFIED'),
    ('weg-dv', 'WEG Data Viewer — acesso a informações técnicas de motores', NULL, NULL,
     'https://www.weg.net/institutional/DK/pt/news/produtos-e-solucoes/weg-cria-aplicativo-para-acesso-as-informacoes-tecnicas-de-motores',
     'Public announcement. Obtain exact documents using the approved access channel; no unit serial was used.', '2021-11-04',
     'PUBLIC', '2026-12-01', NULL, 'VERIFIED'),
    ('weg-cad', 'Biblioteca CAD — Motores Elétricos, 2D/3D', NULL, NULL,
     'https://ecatalog.weg.net/drawings_2d_3d/index.asp?empresa=WMO&language=PT',
     'Direct access returned HTTP 403. W22 files and formats remain unconfirmed.', NULL,
     'PUBLIC', '2026-12-01', NULL, 'PENDING_REVIEW'),
    ('weg-ds-o-5', 'WEG Drive Solutions 3D-Models — O.5', NULL, NULL,
     'https://www.weg-antriebe.de/id-3d-models/motor_typ/O.5.html',
     'Public listing metadata. Pilot geometry is limited to local internal evaluation.', NULL,
     'PUBLIC', '2026-12-01', NULL, 'VERIFIED'),
    ('weg-ds-ep02', 'WEG Drive Solutions 3D-Models — EP02', NULL, NULL,
     'https://www.weg-antriebe.de/id-3d-models/motor_typ/EP02.html',
     'Public listing metadata. Pilot geometry is limited to local internal evaluation.', NULL,
     'PUBLIC', '2026-12-01', NULL, 'VERIFIED'),
    ('weg-ds-o-g5', 'WEG Drive Solutions 3D-Models — O.G5', NULL, NULL,
     'https://www.weg-antriebe.de/id-3d-models/motor_typ/O.G5.html',
     'Public listing metadata. Pilot geometry is limited to local internal evaluation.', NULL,
     'PUBLIC', '2026-12-01', NULL, 'VERIFIED');

INSERT INTO technical_document (code, data_source_id, configuration_revision_id, kind)
SELECT 'w22-product-summary', s.id, r.id, 'PRODUCT_SUMMARY'
FROM data_source s CROSS JOIN configuration_revision r JOIN configuration c ON c.id = r.configuration_id
WHERE s.source_key = 'w22-12218852' AND c.code = '12218852' AND r.revision = 'catalog-summary';

INSERT INTO technical_document (code, data_source_id, family_id, kind)
SELECT d.code, s.id, p.id, d.kind
FROM data_source s JOIN (
    SELECT 'w22-cat' AS source_key, 'w22-technical-catalog' AS code, 'TECHNICAL_CATALOG' AS kind
    UNION ALL SELECT 'w22-exp', 'w22-exploded-poster', 'EXPLODED_VIEW'
) d ON d.source_key = s.source_key
CROSS JOIN product_family p
WHERE p.code = 'w22';

INSERT INTO technical_document (code, data_source_id, kind)
SELECT 'electric-motors-iom', id, 'MAINTENANCE_MANUAL' FROM data_source WHERE source_key = 'w22-iom';

INSERT INTO evidence (source_id, technical_document_id, page, locator, consulted_on)
SELECT d.data_source_id, d.id, e.page, e.locator, '2026-12-01'
FROM technical_document d JOIN (
    SELECT 'w22-product-summary' AS code, NULL AS page, 'Summary of technical characteristics' AS locator
    UNION ALL SELECT 'w22-technical-catalog', 9, 'Construction details: housing'
    UNION ALL SELECT 'w22-technical-catalog', 10, 'Construction details: terminal box'
    UNION ALL SELECT 'w22-technical-catalog', 17, 'Mounting arrangement'
    UNION ALL SELECT 'w22-technical-catalog', 48, 'Visual parts index: frames 63–132'
    UNION ALL SELECT 'w22-technical-catalog', 49, 'Visual parts index: frames 160–200'
    UNION ALL SELECT 'w22-technical-catalog', 50, 'Visual parts index: frames 225–355'
    UNION ALL SELECT 'w22-exploded-poster', 1, 'W22 family exploded illustration'
    UNION ALL SELECT 'electric-motors-iom', 160, 'Definitions: balancing'
) e ON e.code = d.code;

INSERT INTO attribute_definition (code, name_pt, name_en, kind, value_type)
VALUES
    ('power', 'Potência', 'Power', 'TECHNICAL', 'NUMERIC'),
    ('frequency', 'Frequência', 'Frequency', 'TECHNICAL', 'NUMERIC'),
    ('poles', 'Número de polos', 'Number of poles', 'TECHNICAL', 'NUMERIC'),
    ('synchronous-speed', 'Rotação síncrona', 'Synchronous speed', 'TECHNICAL', 'NUMERIC'),
    ('voltage', 'Tensão', 'Voltage', 'TECHNICAL', 'NUMERIC'),
    ('mounting', 'Forma construtiva', 'Mounting arrangement', 'TECHNICAL', 'TEXT'),
    ('protection', 'Grau de proteção', 'Degree of protection', 'TECHNICAL', 'TEXT'),
    ('flange', 'Flange', 'Flange', 'TECHNICAL', 'TEXT'),
    ('terminal-box-position', 'Posição da caixa de ligação', 'Terminal box position', 'TECHNICAL', 'TEXT'),
    ('cooling', 'Refrigeração', 'Cooling', 'TECHNICAL', 'TEXT'),
    ('standard', 'Norma', 'Standard', 'TECHNICAL', 'TEXT'),
    ('shaft-diameter', 'Diâmetro do eixo', 'Shaft diameter', 'DIMENSIONAL', 'NUMERIC');

INSERT INTO attribute_unit (attribute_code, unit)
VALUES ('power', 'cv'), ('power', 'kW'), ('frequency', 'Hz'), ('poles', 'count'),
       ('synchronous-speed', 'rpm'), ('voltage', 'V'), ('shaft-diameter', 'mm');

INSERT INTO technical_claim (configuration_revision_id, attribute_code, value_text, value_number, unit, validation_status, evidence_id)
SELECT r.id, v.attribute_code, v.value_text, v.value_number, v.unit, 'VERIFIED', e.id
FROM configuration_revision r
JOIN configuration c ON c.id = r.configuration_id
JOIN technical_document d ON d.configuration_revision_id = r.id AND d.code = 'w22-product-summary'
JOIN evidence e ON e.technical_document_id = d.id AND e.locator = 'Summary of technical characteristics'
CROSS JOIN (
    SELECT 'power' AS attribute_code, NULL AS value_text, 3 AS value_number, 'cv' AS unit
    UNION ALL SELECT 'frequency', NULL, 60, 'Hz'
    UNION ALL SELECT 'poles', NULL, 4, 'count'
    UNION ALL SELECT 'synchronous-speed', NULL, 1800, 'rpm'
    UNION ALL SELECT 'voltage', NULL, 220, 'V'
    UNION ALL SELECT 'voltage', NULL, 380, 'V'
    UNION ALL SELECT 'voltage', NULL, 440, 'V'
    UNION ALL SELECT 'mounting', 'B34D', NULL, NULL
    UNION ALL SELECT 'protection', 'IP55', NULL, NULL
    UNION ALL SELECT 'flange', 'C-DIN', NULL, NULL
    UNION ALL SELECT 'terminal-box-position', 'esquerda', NULL, NULL
    UNION ALL SELECT 'cooling', 'IC411 - TFVE', NULL, NULL
    UNION ALL SELECT 'standard', 'ABNT NBR 17094', NULL, NULL
) v
WHERE c.code = '12218852' AND r.revision = 'catalog-summary';

INSERT INTO component_category (code, name_pt, name_en)
VALUES
    ('structural-assembly', 'Conjunto estrutural', 'Structural Assembly'),
    ('electromagnetic-assembly', 'Conjunto eletromagnético', 'Electromagnetic Assembly'),
    ('bearing-system', 'Sistema de mancais', 'Bearing System'),
    ('cooling-system', 'Sistema de refrigeração', 'Cooling System'),
    ('electrical-connection-system', 'Sistema de ligação elétrica', 'Electrical Connection System'),
    ('lubrication-system', 'Sistema de lubrificação', 'Lubrication System'),
    ('sealing-system', 'Sistema de vedação', 'Sealing System'),
    ('fasteners', 'Elementos de fixação', 'Fasteners');

INSERT INTO assembly_region (code, name_pt, name_en)
VALUES
    ('drive-end', 'Lado acionado', 'Drive end'),
    ('non-drive-end', 'Lado não acionado', 'Non-drive end'),
    ('terminal-area', 'Área de ligação', 'Terminal area'),
    ('motor-core', 'Núcleo do motor', 'Motor core');

-- An observed callout identifies a family concept. It creates no physical part or assembly instance.
INSERT INTO component (code, name_pt, name_en, category_id, family_id, kind, validation_status, evidence_id)
SELECT v.code, v.name_pt, v.name_en, cc.id, p.id, 'CONCEPT', 'VERIFIED', e.id
FROM (
    SELECT 'w22-housing' AS code, 'Carcaça' AS name_pt, 'Housing' AS name_en, 'structural-assembly' AS category, 48 AS source_page
    UNION ALL SELECT 'w22-front-cover', 'Tampa dianteira', 'Front end shield', 'structural-assembly', 48
    UNION ALL SELECT 'w22-rear-cover', 'Tampa traseira', 'Rear end shield', 'structural-assembly', 48
    UNION ALL SELECT 'w22-rotor', 'Rotor injetado', 'Cast rotor', 'electromagnetic-assembly', 48
    UNION ALL SELECT 'w22-wound-stator', 'Estator bobinado', 'Wound stator', 'electromagnetic-assembly', 48
    UNION ALL SELECT 'w22-front-bearing', 'Rolamento dianteiro', 'Front bearing', 'bearing-system', 48
    UNION ALL SELECT 'w22-rear-bearing', 'Rolamento traseiro', 'Rear bearing', 'bearing-system', 48
    UNION ALL SELECT 'w22-fan', 'Ventilador', 'Fan', 'cooling-system', 48
    UNION ALL SELECT 'w22-fan-cover', 'Tampa defletora', 'Fan cover', 'cooling-system', 48
    UNION ALL SELECT 'w22-terminal-box', 'Caixa de ligação', 'Terminal box', 'electrical-connection-system', 48
    UNION ALL SELECT 'w22-terminal-board', 'Placa de bornes', 'Terminal board', 'electrical-connection-system', 48
    UNION ALL SELECT 'w22-shaft-seal', 'Vedação do eixo', 'Shaft seal', 'sealing-system', 48
    UNION ALL SELECT 'w22-grease-fitting', 'Pino graxeiro', 'Grease fitting', 'lubrication-system', 50
    UNION ALL SELECT 'w22-bearing-retainer', 'Anel de fixação do rolamento', 'Bearing retaining ring', 'fasteners', 50
) v
JOIN component_category cc ON cc.code = v.category
JOIN technical_document d ON d.code = 'w22-technical-catalog'
JOIN product_family p ON p.id = d.family_id
JOIN evidence e ON e.technical_document_id = d.id AND e.page = v.source_page;

INSERT INTO component_alias (component_id, locale, name)
SELECT c.id, a.locale, a.name
FROM component c JOIN (
    SELECT 'w22-housing' AS code, 'pt-BR' AS locale, 'Carcaça do motor' AS name
    UNION ALL SELECT 'w22-housing', 'en-US', 'Motor frame'
    UNION ALL SELECT 'w22-rotor', 'pt-BR', 'Rotor'
    UNION ALL SELECT 'w22-rotor', 'en-US', 'Rotor'
    UNION ALL SELECT 'w22-front-bearing', 'en-US', 'Drive-end bearing'
    UNION ALL SELECT 'w22-rear-bearing', 'en-US', 'Non-drive-end bearing'
    UNION ALL SELECT 'w22-fan-cover', 'pt-BR', 'Defletora'
    UNION ALL SELECT 'w22-fan-cover', 'en-US', 'Fan guard'
    UNION ALL SELECT 'w22-terminal-box', 'pt-BR', 'Caixa de terminais'
    UNION ALL SELECT 'w22-terminal-box', 'en-US', 'Connection box'
) a ON a.code = c.code;

INSERT INTO representation_2d (code, name_pt, name_en, frame_group_id, evidence_id, access_level, validation_status)
SELECT r.code, r.name_pt, r.name_en, g.id, e.id, 'PUBLIC', 'VERIFIED'
FROM (
    SELECT 'w22-p48' AS code, 'Índice visual — carcaças 63–132' AS name_pt, 'Visual index — frames 63–132' AS name_en,
           'w22-63-132' AS group_code, 'w22-technical-catalog' AS document_code, 48 AS source_page
    UNION ALL SELECT 'w22-p49', 'Índice visual — carcaças 160–200', 'Visual index — frames 160–200',
                     'w22-160-200', 'w22-technical-catalog', 49
    UNION ALL SELECT 'w22-p50', 'Índice visual — carcaças 225–355', 'Visual index — frames 225–355',
                     'w22-225-355', 'w22-technical-catalog', 50
    UNION ALL SELECT 'w22-exploded', 'Vista explodida W22', 'W22 exploded view', NULL, 'w22-exploded-poster', 1
) r
JOIN technical_document d ON d.code = r.document_code
JOIN evidence e ON e.technical_document_id = d.id AND e.page = r.source_page
LEFT JOIN frame_group g ON g.code = r.group_code;

INSERT INTO visual_callout (code, representation_id, component_id, source_label, validation_status)
SELECT CONCAT(r.code, '-', c.code), r.id, c.id, c.name_pt, 'VERIFIED'
FROM representation_2d r CROSS JOIN component c
WHERE r.code IN ('w22-p48', 'w22-p49', 'w22-p50')
  AND c.code IN ('w22-housing', 'w22-front-cover', 'w22-rear-cover', 'w22-rotor', 'w22-wound-stator',
                 'w22-front-bearing', 'w22-rear-bearing', 'w22-fan', 'w22-fan-cover',
                 'w22-terminal-box', 'w22-terminal-board', 'w22-shaft-seal')
UNION ALL
SELECT CONCAT(r.code, '-', c.code), r.id, c.id, c.name_pt, 'VERIFIED'
FROM representation_2d r CROSS JOIN component c
WHERE r.code = 'w22-p50' AND c.code IN ('w22-grease-fitting', 'w22-bearing-retainer');

INSERT INTO glossary_term (code, name_pt, name_en, definition_pt, definition_en, validation_status, evidence_id)
SELECT t.code, t.name_pt, t.name_en, t.definition_pt, t.definition_en, 'VERIFIED', e.id
FROM (
    SELECT 'mounting-arrangement' AS code, 'Forma construtiva' AS name_pt, 'Mounting arrangement' AS name_en,
           'Designação da montagem do motor. No catálogo W22, a letra adicional identifica a posição da caixa de ligação conforme a convenção WEG.' AS definition_pt,
           'Motor mounting designation. In the W22 catalog, the additional letter identifies the terminal box position under the WEG convention.' AS definition_en,
           'w22-technical-catalog' AS document_code, 17 AS source_page
    UNION ALL SELECT 'balancing', 'Balanceamento', 'Balancing',
                     'Ajuste da distribuição de massa para limitar as forças e vibrações causadas pelo desbalanceamento do rotor.',
                     'Adjustment of mass distribution to limit rotor unbalance forces and vibration.',
                     'electric-motors-iom', 160
) t
JOIN technical_document d ON d.code = t.document_code
JOIN evidence e ON e.technical_document_id = d.id AND e.page = t.source_page;

INSERT INTO evidence (source_id, locator, consulted_on)
SELECT s.id, m.locator, '2026-12-01'
FROM data_source s JOIN (
    SELECT 'weg-ds-o-5' AS source_key, 'OD5_B3.stp' AS locator
    UNION ALL SELECT 'weg-ds-o-5', 'OD5_B14_FT65.stp'
    UNION ALL SELECT 'weg-ds-ep02', 'EP02_KK_B3.stp'
    UNION ALL SELECT 'weg-ds-o-g5', 'ODG5_FB30.stp'
) m ON m.source_key = s.source_key;

INSERT INTO model_3d (code, name_pt, name_en, family_id, format, structure, access_level, validation_status, evidence_id)
SELECT m.code, m.name, m.name, p.id, 'GLB', 'SINGLE_BODY', 'LOCAL_EVALUATION', 'VERIFIED', e.id
FROM (
    SELECT 'od5-b3' AS code, 'OD5 B3' AS name, 'o-5' AS family, 'weg-ds-o-5' AS source_key, 'OD5_B3.stp' AS locator
    UNION ALL SELECT 'od5-b14-ft65', 'OD5 B14 FT65', 'o-5', 'weg-ds-o-5', 'OD5_B14_FT65.stp'
    UNION ALL SELECT 'ep02-kk-b3', 'EP02 KK B3', 'ep02', 'weg-ds-ep02', 'EP02_KK_B3.stp'
    UNION ALL SELECT 'odg5-fb30', 'ODG5 FB30', 'o-g5', 'weg-ds-o-g5', 'ODG5_FB30.stp'
) m
JOIN product_family p ON p.code = m.family
JOIN data_source s ON s.source_key = m.source_key
JOIN evidence e ON e.source_id = s.id AND e.locator = m.locator;
