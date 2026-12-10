-- Technical summaries support SKU-specific claims. Family illustrations identify
-- component concepts without declaring physical part numbers or compatibility.
INSERT INTO attribute_definition (code, name_pt, name_en, kind, value_type)
VALUES ('efficiency-class', 'Classe de eficiência', 'Efficiency class', 'TECHNICAL', 'TEXT');

INSERT INTO technical_claim (configuration_revision_id, attribute_code, value_number, unit, validation_status, evidence_id)
SELECT r.id, 'phases', 3, 'count', 'VERIFIED', e.id
FROM configuration c
JOIN configuration_revision r ON r.configuration_id = c.id
JOIN technical_document d ON d.configuration_revision_id = r.id
JOIN evidence e ON e.technical_document_id = d.id AND e.locator = 'Summary of technical characteristics'
WHERE c.code IN ('10291694','11407136','12217866','12218852','12218853','12674982',
    '12808933','12981436','13000947','13002042','13002371','13008107','13010364',
    '13692380','14796992','16166691','16174907','17731915','17732059','18049139','18051394');

INSERT INTO technical_claim (configuration_revision_id, attribute_code, value_text, validation_status, evidence_id)
SELECT r.id, 'efficiency-class',
       CASE WHEN c.code = '18049139' THEN 'IE5' ELSE 'IR3' END,
       'VERIFIED', e.id
FROM configuration c
JOIN configuration_revision r ON r.configuration_id = c.id
JOIN technical_document d ON d.configuration_revision_id = r.id
JOIN evidence e ON e.technical_document_id = d.id AND e.locator = 'Summary of technical characteristics'
WHERE c.code IN ('12217866','12218852','12218853','13010364','13692380','18049139');

-- Bilingual functional descriptions for the already verified W22 callouts.
SET @w22_functions = '[["bearing-retainer","Retém o rolamento na direção axial dentro do conjunto de mancal.","Retains the bearing axially within the bearing assembly."],
["fan","Move o ar de refrigeração ao redor da carcaça.","Moves cooling air around the frame."],
["fan-cover","Protege o ventilador e direciona a entrada de ar durante a operação.","Guards the fan and guides incoming cooling air during operation."],
["front-bearing","Apoia o eixo no lado acionado e permite sua rotação.","Supports the rotating shaft at the drive end."],
["front-cover","Fecha a extremidade acionada e aloja o apoio do eixo.","Closes the drive end and houses the shaft support."],
["grease-fitting","É a entrada usada para alimentar graxa no mancal em versões relubrificáveis.","Provides a grease inlet on regreasable bearing assemblies."],
["housing","Abriga o estator e sustenta os conjuntos montados nas extremidades.","Houses the stator and supports the assemblies mounted at the ends."],
["rear-bearing","Apoia o eixo no lado oposto à carga acionada.","Supports the shaft at the end opposite the driven load."],
["rear-cover","Fecha a extremidade traseira e recebe o mancal traseiro.","Closes the rear of the motor and houses the non-drive-end bearing."],
["rotor","O núcleo e a gaiola de barras giram com o eixo quando o estator é energizado.","The core and squirrel cage rotate with the shaft when the stator is energized."],
["shaft-seal","Contorna a passagem do eixo e ajuda a limitar a entrada de contaminantes.","Surrounds the shaft opening and helps limit contaminant ingress."],
["terminal-board","Reúne os bornes que conectam os condutores aos enrolamentos.","Carries the terminals that connect conductors to the windings."],
["terminal-box","Abriga a placa de bornes e as conexões elétricas do motor.","Houses the terminal board and the motor electrical connections."],
["wound-stator","O núcleo fixo abriga as bobinas que geram o campo magnético girante.","The stationary core holds the windings that generate the rotating magnetic field."]]';
UPDATE component c
JOIN JSON_TABLE(@w22_functions, '$[*]' COLUMNS (
    code VARCHAR(64) PATH '$[0]', pt VARCHAR(400) PATH '$[1]', en VARCHAR(400) PATH '$[2]'
)) definition ON c.code = CONCAT('w22-', definition.code)
SET c.description_pt = definition.pt, c.description_en = definition.en;
SET @w22_functions = NULL;

SET @family_references = '[["w21xdb","weg-w21-industrial","50009275","https://static.weg.net/medias/downloadcenter/h6f/heb/WEG-motores-aplicacoes-industriais-50009275-brochure-portuguese-web.pdf",14,"WEG W21Xdb construction overview",[["w21xdb-frame","Carcaça W21Xdb","W21Xdb frame","Carcaça aletada de ferro fundido que abriga o conjunto eletromagnético.","Finned cast-iron frame enclosing the electromagnetic assembly.","structural-assembly"],["w21xdb-terminal-box","Caixa de ligação W21Xdb","W21Xdb terminal box","Compartimento de entrada dos cabos de alimentação.","Enclosure for the incoming power cables.","electrical-connection-system"]]],
["w50","weg-w50-industrial","50009275","https://static.weg.net/medias/downloadcenter/h6f/heb/WEG-motores-aplicacoes-industriais-50009275-brochure-portuguese-web.pdf",5,"WEG W50 construction and cooling",[["w50-finned-frame","Carcaça aletada W50","W50 finned frame","As aletas externas participam da troca térmica com o ar de refrigeração.","The external fins transfer heat to the cooling air.","structural-assembly"]]],
["w22-motofreio","weg-w22-brake-50048538","50048538","https://static.weg.net/medias/downloadcenter/hb1/hc0/WEG-WMO-w22-motofreio-motor-eletrico-trifasico-50048538-brochure-portuguese-web.pdf",2,"Visual index of the motor and brake",[["w22-brake-disc","Disco de frenagem W22 Motofreio","W22 brake disc","O disco é a superfície de atrito do freio eletromagnético representado no índice visual.","The disc provides the friction surface of the electromagnetic brake in the visual index.","electromagnetic-assembly"],["w22-brake-coil","Eletroímã W22 Motofreio","W22 brake electromagnet","O eletroímã atua no conjunto que libera o disco para rotação.","The electromagnet actuates the assembly that releases the disc for rotation.","electromagnetic-assembly"]]],
["w60","weg-w60-50084225","50084225","https://static.weg.net/medias/downloadcenter/h07/he0/WEG-w60-three-phase-induction-motor-50084225-brochure-english-web.pdf",32,"Visual index: IC611 air-to-air heat exchanger",[["w60-air-heat-exchanger","Trocador ar-ar W60 IC611","W60 IC611 air-to-air heat exchanger","Na variante IC611, o módulo sobre a carcaça dissipa calor entre o ar interno e o ambiente.","On the IC611 variant, the module above the frame transfers heat between internal and ambient air.","cooling-system"]]],
["w12","weg-w12-50084475","50084475","https://static.weg.net/medias/downloadcenter/h36/hbe/WEG-W12-motor-eletrico-monofasico-e-trifasico-50084475-brochure-portuguese-web.pdf",11,"W12 construction and IC411 ventilation",[["w12-fan","Ventilador externo W12 IC411","W12 IC411 external fan","O ventilador desloca ar sobre as aletas da carcaça fechada.","The fan moves air over the fins of the enclosed frame.","cooling-system"],["w12-fan-cover","Tampa defletora W12 IC411","W12 IC411 fan cover","A tampa protege o ventilador e direciona o fluxo para a carcaça.","The cover guards the fan and directs airflow toward the frame.","cooling-system"]]],
["jet-pump-c","weg-jet-pump-50105482","50105482","https://static.weg.net/medias/downloadcenter/h3d/h74/WEG-WMO-jet-pump-motors-50105482-pamphlet-es-web.pdf",2,"Single-phase construction and capacitor options",[["jet-pump-run-capacitor","Capacitor permanente Jet Pump","Jet Pump run capacitor","Integra o circuito do enrolamento auxiliar na versão com capacitor permanente.","Forms part of the auxiliary winding circuit on the permanent-capacitor variant.","electrical-connection-system"]]],
["w01","weg-w01-50009269","50009269","https://static.weg.net/medias/downloadcenter/h9a/h9f/WEG-w01-rolled-steel-fractional-horsepower-motor-50009269-brochure-english-web.pdf",12,"W01 rolled-steel frame construction",[["w01-rolled-frame","Carcaça de chapa W01","W01 rolled-steel frame","Estrutura de chapa de aço que envolve o conjunto fixo do motor.","Rolled-steel shell surrounding the stationary assembly.","structural-assembly"]]],
["shark","weg-shark-washdown","Shark","https://www.weg.net/institutional/AM/en/solutions/food-and-beverage/motors",null,"Washdown motors comparison for Shark",[["shark-housing","Carcaça Shark","Shark frame","A carcaça lisa em aço inoxidável tem forma voltada ao uso em ambientes com lavagem.","The smooth stainless-steel frame is designed for washdown applications.","structural-assembly"]]],
["w23-sync","weg-w23-sync-50137246","50137246","https://static.weg.net/medias/downloadcenter/hd6/h93/WEG-WMO-W23-sync-plus-iec-50137246-brochure-english-web.pdf",4,"W23 Sync+ construction and cooling",[["w23-sync-frame","Carcaça W23 Sync+","W23 Sync+ frame","O corpo aletado aumenta a área externa disponível para a troca de calor.","The fins increase the available external surface area for heat transfer.","structural-assembly"]]]]';
INSERT INTO data_source (source_key, title, document_code, source_url, rights_note, access_level, consulted_on, validation_status)
SELECT ref.source_key, ref.locator, ref.doc_code, ref.url, 'Official WEG visual reference. Attributed descriptions and source link.', 'PUBLIC', '2026-12-10', 'VERIFIED'
FROM JSON_TABLE(@family_references, '$[*]' COLUMNS (
    source_key VARCHAR(64) PATH '$[1]', doc_code VARCHAR(64) PATH '$[2]',
    url VARCHAR(900) PATH '$[3]', locator VARCHAR(160) PATH '$[5]'
)) ref;

INSERT INTO technical_document (code, data_source_id, family_id, kind)
SELECT ref.source_key, s.id, f.id, 'TECHNICAL_CATALOG'
FROM JSON_TABLE(@family_references, '$[*]' COLUMNS (
    family_code VARCHAR(64) PATH '$[0]', source_key VARCHAR(64) PATH '$[1]'
)) ref
JOIN data_source s ON s.source_key = ref.source_key
JOIN product_family f ON f.code = ref.family_code;

INSERT INTO evidence (source_id, technical_document_id, page, locator, consulted_on)
SELECT d.data_source_id, d.id, ref.page_number, ref.locator, '2026-12-10'
FROM JSON_TABLE(@family_references, '$[*]' COLUMNS (
    source_key VARCHAR(64) PATH '$[1]', page_number INT PATH '$[4]', locator VARCHAR(160) PATH '$[5]'
)) ref
JOIN technical_document d ON d.code = ref.source_key;

INSERT INTO component (code, name_pt, name_en, description_pt, description_en,
    category_id, family_id, kind, validation_status, evidence_id)
SELECT ref.code, ref.name_pt, ref.name_en, ref.pt, ref.en,
    cc.id, d.family_id, 'CONCEPT', 'VERIFIED', e.id
FROM JSON_TABLE(@family_references, '$[*]' COLUMNS (
    source_key VARCHAR(64) PATH '$[1]',
    NESTED PATH '$[6][*]' COLUMNS (
        code VARCHAR(64) PATH '$[0]', name_pt VARCHAR(160) PATH '$[1]', name_en VARCHAR(160) PATH '$[2]',
        pt VARCHAR(400) PATH '$[3]', en VARCHAR(400) PATH '$[4]', category VARCHAR(64) PATH '$[5]'
    )
)) ref
JOIN technical_document d ON d.code = ref.source_key
JOIN evidence e ON e.technical_document_id = d.id
JOIN component_category cc ON cc.code = ref.category;
SET @family_references = NULL;
