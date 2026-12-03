CREATE TABLE validation_state (
    code VARCHAR(20) PRIMARY KEY
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;

INSERT INTO validation_state (code) VALUES
    ('VERIFIED'), ('PENDING_REVIEW'), ('UNKNOWN'), ('NOT_APPLICABLE'), ('ILLUSTRATIVE'), ('DEPRECATED');

ALTER TABLE data_source
    ADD COLUMN source_key VARCHAR(64) UNIQUE,
    ADD COLUMN access_level VARCHAR(24) NOT NULL DEFAULT 'RESTRICTED',
    ADD COLUMN consulted_on DATE,
    ADD COLUMN url_document_code VARCHAR(100),
    ADD COLUMN validation_status VARCHAR(20) NOT NULL DEFAULT 'PENDING_REVIEW',
    ADD CONSTRAINT ck_source_access CHECK (access_level IN ('PUBLIC', 'RESTRICTED')),
    ADD CONSTRAINT fk_source_state FOREIGN KEY (validation_status) REFERENCES validation_state (code);

CREATE TABLE product_category (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    code VARCHAR(64) NOT NULL UNIQUE,
    name_pt VARCHAR(160) NOT NULL,
    name_en VARCHAR(160) NOT NULL
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;

CREATE TABLE product_family (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    code VARCHAR(64) NOT NULL UNIQUE,
    name_pt VARCHAR(160) NOT NULL,
    name_en VARCHAR(160) NOT NULL,
    category_id BIGINT UNSIGNED NOT NULL,
    FOREIGN KEY (category_id) REFERENCES product_category (id)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;

CREATE TABLE product_model (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    code VARCHAR(64) NOT NULL UNIQUE,
    name_pt VARCHAR(160) NOT NULL,
    name_en VARCHAR(160) NOT NULL,
    family_id BIGINT UNSIGNED NOT NULL,
    FOREIGN KEY (family_id) REFERENCES product_family (id)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;

CREATE TABLE frame_group (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    code VARCHAR(64) NOT NULL UNIQUE,
    name_pt VARCHAR(160) NOT NULL,
    name_en VARCHAR(160) NOT NULL,
    family_id BIGINT UNSIGNED NOT NULL,
    frame_min SMALLINT UNSIGNED NOT NULL,
    frame_max SMALLINT UNSIGNED NOT NULL,
    UNIQUE (family_id, frame_min, frame_max),
    CONSTRAINT ck_frame_range CHECK (frame_min > 0 AND frame_max >= frame_min),
    FOREIGN KEY (family_id) REFERENCES product_family (id)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;

CREATE TABLE configuration (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    code VARCHAR(64) NOT NULL UNIQUE,
    name_pt VARCHAR(160) NOT NULL,
    name_en VARCHAR(160) NOT NULL,
    model_id BIGINT UNSIGNED NOT NULL,
    frame VARCHAR(32),
    mounting VARCHAR(32),
    frame_group_id BIGINT UNSIGNED,
    FOREIGN KEY (model_id) REFERENCES product_model (id),
    FOREIGN KEY (frame_group_id) REFERENCES frame_group (id)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;

CREATE TABLE configuration_revision (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    configuration_id BIGINT UNSIGNED NOT NULL,
    revision VARCHAR(64) NOT NULL,
    manufacturer_revision VARCHAR(64),
    validation_status VARCHAR(20) NOT NULL DEFAULT 'PENDING_REVIEW',
    UNIQUE (configuration_id, revision),
    FOREIGN KEY (configuration_id) REFERENCES configuration (id),
    FOREIGN KEY (validation_status) REFERENCES validation_state (code)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;

CREATE TABLE technical_document (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    code VARCHAR(64) NOT NULL UNIQUE,
    data_source_id BIGINT UNSIGNED NOT NULL,
    family_id BIGINT UNSIGNED,
    configuration_revision_id BIGINT UNSIGNED,
    kind VARCHAR(40) NOT NULL,
    UNIQUE (id, data_source_id),
    CONSTRAINT ck_document_scope CHECK (family_id IS NULL OR configuration_revision_id IS NULL),
    FOREIGN KEY (data_source_id) REFERENCES data_source (id),
    FOREIGN KEY (family_id) REFERENCES product_family (id),
    FOREIGN KEY (configuration_revision_id) REFERENCES configuration_revision (id)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;

CREATE TABLE evidence (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    source_id BIGINT UNSIGNED NOT NULL,
    technical_document_id BIGINT UNSIGNED,
    page SMALLINT UNSIGNED,
    locator VARCHAR(240),
    consulted_on DATE NOT NULL,
    CONSTRAINT ck_evidence_page CHECK (page IS NULL OR page > 0),
    FOREIGN KEY (source_id) REFERENCES data_source (id),
    FOREIGN KEY (technical_document_id, source_id) REFERENCES technical_document (id, data_source_id)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;

CREATE TABLE component_category (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    code VARCHAR(64) NOT NULL UNIQUE,
    name_pt VARCHAR(160) NOT NULL,
    name_en VARCHAR(160) NOT NULL
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;

CREATE TABLE component (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    code VARCHAR(64) NOT NULL UNIQUE,
    name_pt VARCHAR(160) NOT NULL,
    name_en VARCHAR(160) NOT NULL,
    category_id BIGINT UNSIGNED NOT NULL,
    family_id BIGINT UNSIGNED,
    kind VARCHAR(12) NOT NULL,
    part_number VARCHAR(100),
    validation_status VARCHAR(20) NOT NULL DEFAULT 'PENDING_REVIEW',
    evidence_id BIGINT UNSIGNED,
    UNIQUE (id, kind),
    INDEX ix_component_part_number (part_number),
    CONSTRAINT ck_component_kind CHECK (
        (kind = 'CONCEPT' AND part_number IS NULL)
        OR (kind = 'PART' AND part_number IS NOT NULL AND CHAR_LENGTH(TRIM(part_number)) > 0)
    ),
    CONSTRAINT ck_component_evidence CHECK (validation_status <> 'VERIFIED' OR evidence_id IS NOT NULL),
    FOREIGN KEY (category_id) REFERENCES component_category (id),
    FOREIGN KEY (family_id) REFERENCES product_family (id),
    FOREIGN KEY (validation_status) REFERENCES validation_state (code),
    FOREIGN KEY (evidence_id) REFERENCES evidence (id)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;

CREATE TABLE material (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    code VARCHAR(64) NOT NULL UNIQUE,
    name_pt VARCHAR(160) NOT NULL,
    name_en VARCHAR(160) NOT NULL,
    designation VARCHAR(100),
    validation_status VARCHAR(20) NOT NULL DEFAULT 'PENDING_REVIEW',
    evidence_id BIGINT UNSIGNED,
    CONSTRAINT ck_material_evidence CHECK (validation_status <> 'VERIFIED' OR evidence_id IS NOT NULL),
    FOREIGN KEY (validation_status) REFERENCES validation_state (code),
    FOREIGN KEY (evidence_id) REFERENCES evidence (id)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;

CREATE TABLE part_revision (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    component_id BIGINT UNSIGNED NOT NULL,
    component_kind VARCHAR(12) NOT NULL DEFAULT 'PART',
    revision VARCHAR(64) NOT NULL,
    material_id BIGINT UNSIGNED,
    validation_status VARCHAR(20) NOT NULL DEFAULT 'PENDING_REVIEW',
    evidence_id BIGINT UNSIGNED,
    UNIQUE (component_id, revision),
    CONSTRAINT ck_part_revision_kind CHECK (component_kind = 'PART'),
    CONSTRAINT ck_part_revision_evidence CHECK (validation_status <> 'VERIFIED' OR evidence_id IS NOT NULL),
    FOREIGN KEY (component_id, component_kind) REFERENCES component (id, kind),
    FOREIGN KEY (material_id) REFERENCES material (id),
    FOREIGN KEY (validation_status) REFERENCES validation_state (code),
    FOREIGN KEY (evidence_id) REFERENCES evidence (id)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;

CREATE TABLE component_alias (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    component_id BIGINT UNSIGNED NOT NULL,
    locale VARCHAR(8) NOT NULL,
    name VARCHAR(160) NOT NULL,
    UNIQUE (component_id, locale, name),
    INDEX ix_component_alias_name (name, locale),
    CONSTRAINT ck_alias_locale CHECK (locale IN ('pt-BR', 'en-US')),
    FOREIGN KEY (component_id) REFERENCES component (id)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;

CREATE TABLE assembly_region (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    code VARCHAR(64) NOT NULL UNIQUE,
    name_pt VARCHAR(160) NOT NULL,
    name_en VARCHAR(160) NOT NULL
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;

CREATE TABLE assembly (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    code VARCHAR(64) NOT NULL,
    configuration_revision_id BIGINT UNSIGNED NOT NULL,
    revision VARCHAR(64) NOT NULL,
    validation_status VARCHAR(20) NOT NULL DEFAULT 'PENDING_REVIEW',
    evidence_id BIGINT UNSIGNED,
    UNIQUE (configuration_revision_id, code, revision),
    CONSTRAINT ck_assembly_evidence CHECK (validation_status <> 'VERIFIED' OR evidence_id IS NOT NULL),
    FOREIGN KEY (configuration_revision_id) REFERENCES configuration_revision (id),
    FOREIGN KEY (validation_status) REFERENCES validation_state (code),
    FOREIGN KEY (evidence_id) REFERENCES evidence (id)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;

CREATE TABLE assembly_instance (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    code VARCHAR(64) NOT NULL UNIQUE,
    assembly_id BIGINT UNSIGNED NOT NULL,
    part_revision_id BIGINT UNSIGNED NOT NULL,
    region_id BIGINT UNSIGNED,
    quantity INT UNSIGNED,
    validation_status VARCHAR(20) NOT NULL DEFAULT 'PENDING_REVIEW',
    evidence_id BIGINT UNSIGNED,
    CONSTRAINT ck_instance_quantity CHECK (quantity IS NULL OR quantity > 0),
    CONSTRAINT ck_instance_evidence CHECK (validation_status <> 'VERIFIED' OR evidence_id IS NOT NULL),
    FOREIGN KEY (assembly_id) REFERENCES assembly (id),
    FOREIGN KEY (part_revision_id) REFERENCES part_revision (id),
    FOREIGN KEY (region_id) REFERENCES assembly_region (id),
    FOREIGN KEY (validation_status) REFERENCES validation_state (code),
    FOREIGN KEY (evidence_id) REFERENCES evidence (id)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;

CREATE TABLE attribute_definition (
    code VARCHAR(64) PRIMARY KEY,
    name_pt VARCHAR(160) NOT NULL,
    name_en VARCHAR(160) NOT NULL,
    kind VARCHAR(12) NOT NULL,
    value_type VARCHAR(8) NOT NULL,
    CONSTRAINT ck_attribute_type CHECK (
        (kind = 'TECHNICAL' AND value_type IN ('TEXT', 'NUMERIC'))
        OR (kind = 'DIMENSIONAL' AND value_type = 'NUMERIC')
    )
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;

CREATE TABLE attribute_unit (
    attribute_code VARCHAR(64) NOT NULL,
    unit VARCHAR(24) NOT NULL,
    PRIMARY KEY (attribute_code, unit),
    FOREIGN KEY (attribute_code) REFERENCES attribute_definition (code)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;

CREATE TABLE technical_claim (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    configuration_revision_id BIGINT UNSIGNED,
    component_id BIGINT UNSIGNED,
    part_revision_id BIGINT UNSIGNED,
    attribute_code VARCHAR(64) NOT NULL,
    value_text VARCHAR(300),
    value_number DECIMAL(20, 8),
    unit VARCHAR(24),
    tolerance_minus DECIMAL(20, 8),
    tolerance_plus DECIMAL(20, 8),
    validation_status VARCHAR(20) NOT NULL,
    evidence_id BIGINT UNSIGNED,
    recorded_at TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    CONSTRAINT ck_claim_target CHECK (
        (configuration_revision_id IS NOT NULL) + (component_id IS NOT NULL) + (part_revision_id IS NOT NULL) = 1
    ),
    CONSTRAINT ck_claim_value CHECK (
        (value_number IS NOT NULL AND value_text IS NULL AND unit IS NOT NULL)
        OR (value_number IS NULL AND unit IS NULL AND tolerance_minus IS NULL AND tolerance_plus IS NULL)
    ),
    CONSTRAINT ck_claim_tolerance CHECK (
        (tolerance_minus IS NULL OR tolerance_minus >= 0) AND (tolerance_plus IS NULL OR tolerance_plus >= 0)
    ),
    CONSTRAINT ck_claim_empty CHECK (
        validation_status NOT IN ('UNKNOWN', 'NOT_APPLICABLE') OR (value_text IS NULL AND value_number IS NULL)
    ),
    CONSTRAINT ck_claim_verified CHECK (
        validation_status <> 'VERIFIED' OR (evidence_id IS NOT NULL AND (value_text IS NOT NULL OR value_number IS NOT NULL))
    ),
    INDEX ix_claim_configuration (configuration_revision_id, attribute_code, validation_status),
    INDEX ix_claim_component (component_id, attribute_code, validation_status),
    INDEX ix_claim_part (part_revision_id, attribute_code, validation_status),
    FOREIGN KEY (configuration_revision_id) REFERENCES configuration_revision (id),
    FOREIGN KEY (component_id) REFERENCES component (id),
    FOREIGN KEY (part_revision_id) REFERENCES part_revision (id),
    FOREIGN KEY (attribute_code) REFERENCES attribute_definition (code),
    FOREIGN KEY (attribute_code, unit) REFERENCES attribute_unit (attribute_code, unit),
    FOREIGN KEY (validation_status) REFERENCES validation_state (code),
    FOREIGN KEY (evidence_id) REFERENCES evidence (id)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;

CREATE TABLE compatibility (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    configuration_revision_id BIGINT UNSIGNED NOT NULL,
    part_revision_id BIGINT UNSIGNED NOT NULL,
    outcome VARCHAR(16),
    validation_status VARCHAR(20) NOT NULL DEFAULT 'PENDING_REVIEW',
    evidence_id BIGINT UNSIGNED,
    CONSTRAINT ck_compatibility_outcome CHECK (outcome IS NULL OR outcome IN ('COMPATIBLE', 'INCOMPATIBLE')),
    CONSTRAINT ck_compatibility_unknown CHECK (
        validation_status NOT IN ('UNKNOWN', 'NOT_APPLICABLE') OR outcome IS NULL
    ),
    CONSTRAINT ck_compatibility_verified CHECK (
        validation_status <> 'VERIFIED' OR (evidence_id IS NOT NULL AND outcome IS NOT NULL)
    ),
    INDEX ix_compatibility_lookup (configuration_revision_id, part_revision_id, validation_status),
    FOREIGN KEY (configuration_revision_id) REFERENCES configuration_revision (id),
    FOREIGN KEY (part_revision_id) REFERENCES part_revision (id),
    FOREIGN KEY (validation_status) REFERENCES validation_state (code),
    FOREIGN KEY (evidence_id) REFERENCES evidence (id)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;

CREATE TABLE glossary_term (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    code VARCHAR(64) NOT NULL UNIQUE,
    name_pt VARCHAR(160) NOT NULL,
    name_en VARCHAR(160) NOT NULL,
    definition_pt VARCHAR(512) NOT NULL,
    definition_en VARCHAR(512) NOT NULL,
    validation_status VARCHAR(20) NOT NULL DEFAULT 'PENDING_REVIEW',
    evidence_id BIGINT UNSIGNED,
    CONSTRAINT ck_glossary_evidence CHECK (validation_status <> 'VERIFIED' OR evidence_id IS NOT NULL),
    FOREIGN KEY (validation_status) REFERENCES validation_state (code),
    FOREIGN KEY (evidence_id) REFERENCES evidence (id)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;

CREATE TABLE representation_2d (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    code VARCHAR(64) NOT NULL UNIQUE,
    name_pt VARCHAR(160) NOT NULL,
    name_en VARCHAR(160) NOT NULL,
    frame_group_id BIGINT UNSIGNED,
    configuration_revision_id BIGINT UNSIGNED,
    evidence_id BIGINT UNSIGNED NOT NULL,
    access_level VARCHAR(24) NOT NULL DEFAULT 'RESTRICTED',
    validation_status VARCHAR(20) NOT NULL DEFAULT 'PENDING_REVIEW',
    CONSTRAINT ck_representation_scope CHECK (frame_group_id IS NULL OR configuration_revision_id IS NULL),
    CONSTRAINT ck_representation_access CHECK (access_level IN ('PUBLIC', 'RESTRICTED')),
    FOREIGN KEY (frame_group_id) REFERENCES frame_group (id),
    FOREIGN KEY (configuration_revision_id) REFERENCES configuration_revision (id),
    FOREIGN KEY (validation_status) REFERENCES validation_state (code),
    FOREIGN KEY (evidence_id) REFERENCES evidence (id)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;

CREATE TABLE visual_callout (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    code VARCHAR(64) NOT NULL UNIQUE,
    representation_id BIGINT UNSIGNED NOT NULL,
    component_id BIGINT UNSIGNED NOT NULL,
    source_label VARCHAR(160) NOT NULL,
    region_geometry JSON,
    validation_status VARCHAR(20) NOT NULL DEFAULT 'PENDING_REVIEW',
    FOREIGN KEY (representation_id) REFERENCES representation_2d (id),
    FOREIGN KEY (component_id) REFERENCES component (id),
    FOREIGN KEY (validation_status) REFERENCES validation_state (code)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;

CREATE TABLE model_3d (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    code VARCHAR(64) NOT NULL UNIQUE,
    name_pt VARCHAR(160) NOT NULL,
    name_en VARCHAR(160) NOT NULL,
    family_id BIGINT UNSIGNED NOT NULL,
    configuration_revision_id BIGINT UNSIGNED,
    format VARCHAR(24) NOT NULL,
    structure VARCHAR(24) NOT NULL,
    access_level VARCHAR(24) NOT NULL DEFAULT 'RESTRICTED',
    validation_status VARCHAR(20) NOT NULL DEFAULT 'PENDING_REVIEW',
    evidence_id BIGINT UNSIGNED,
    CONSTRAINT ck_model_structure CHECK (structure IN ('SINGLE_BODY', 'ASSEMBLY', 'INCOMPLETE', 'UNKNOWN')),
    CONSTRAINT ck_model_access CHECK (access_level IN ('PUBLIC', 'LOCAL_EVALUATION', 'RESTRICTED')),
    CONSTRAINT ck_model_evidence CHECK (validation_status <> 'VERIFIED' OR evidence_id IS NOT NULL),
    FOREIGN KEY (family_id) REFERENCES product_family (id),
    FOREIGN KEY (configuration_revision_id) REFERENCES configuration_revision (id),
    FOREIGN KEY (validation_status) REFERENCES validation_state (code),
    FOREIGN KEY (evidence_id) REFERENCES evidence (id)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;

CREATE TABLE geometry_mapping (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    assembly_instance_id BIGINT UNSIGNED NOT NULL,
    visual_callout_id BIGINT UNSIGNED,
    model_3d_id BIGINT UNSIGNED,
    geometry_key VARCHAR(160),
    validation_status VARCHAR(20) NOT NULL DEFAULT 'PENDING_REVIEW',
    evidence_id BIGINT UNSIGNED,
    UNIQUE (assembly_instance_id, visual_callout_id),
    UNIQUE (assembly_instance_id, model_3d_id, geometry_key),
    CONSTRAINT ck_geometry_reference CHECK (
        (visual_callout_id IS NOT NULL AND model_3d_id IS NULL AND geometry_key IS NULL)
        OR (visual_callout_id IS NULL AND model_3d_id IS NOT NULL AND geometry_key IS NOT NULL)
    ),
    CONSTRAINT ck_geometry_evidence CHECK (validation_status <> 'VERIFIED' OR evidence_id IS NOT NULL),
    FOREIGN KEY (assembly_instance_id) REFERENCES assembly_instance (id),
    FOREIGN KEY (visual_callout_id) REFERENCES visual_callout (id),
    FOREIGN KEY (model_3d_id) REFERENCES model_3d (id),
    FOREIGN KEY (validation_status) REFERENCES validation_state (code),
    FOREIGN KEY (evidence_id) REFERENCES evidence (id)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;

CREATE TABLE catalog_audit (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    actor VARCHAR(128) NOT NULL,
    action VARCHAR(64) NOT NULL,
    target_code VARCHAR(160) NOT NULL,
    recorded_at TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    details TEXT NOT NULL,
    INDEX ix_audit_target_time (target_code, recorded_at)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;
