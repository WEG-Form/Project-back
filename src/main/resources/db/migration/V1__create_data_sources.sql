CREATE TABLE data_source (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    title VARCHAR(255) NOT NULL,
    document_code VARCHAR(100),
    revision VARCHAR(64),
    source_url VARCHAR(1024),
    rights_note VARCHAR(512) NOT NULL,
    published_on DATE,
    recorded_at TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    PRIMARY KEY (id),
    INDEX ix_data_source_document_revision (document_code, revision)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;
