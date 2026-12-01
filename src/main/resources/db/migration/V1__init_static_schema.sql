-- =========================================================
-- V1: Static Metadata Schema (Patches, Traits, Champions, Items, Augments)
-- =========================================================

CREATE TABLE patches
(
    id          BIGSERIAL PRIMARY KEY,
    code        VARCHAR(20) NOT NULL UNIQUE,
    set_number  INT         NOT NULL,
    set_name    VARCHAR(100),
    is_current  BOOLEAN     NOT NULL DEFAULT FALSE,
    released_at TIMESTAMPTZ,
    updated_at  TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE traits
(
    id             BIGSERIAL PRIMARY KEY,
    set_number     INT          NOT NULL,
    api_name       VARCHAR(100) NOT NULL,
    name_vi        VARCHAR(120) NOT NULL,
    name_en        VARCHAR(120) NOT NULL,
    description_vi TEXT,
    description_en TEXT,
    icon_url       VARCHAR(500),
    breakpoints    JSONB        NOT NULL DEFAULT '[]'::jsonb,
    CONSTRAINT uk_traits_set_api_name UNIQUE (set_number, api_name)
);

CREATE TABLE champions
(
    id         BIGSERIAL PRIMARY KEY,
    set_number INT          NOT NULL,
    api_name   VARCHAR(100) NOT NULL,
    name_vi    VARCHAR(120) NOT NULL,
    name_en    VARCHAR(120) NOT NULL,
    cost       SMALLINT     NOT NULL,
    role       VARCHAR(50),
    icon_url   VARCHAR(500),
    tile_url   VARCHAR(500),
    CONSTRAINT uk_champions_set_api_name UNIQUE (set_number, api_name)
);

CREATE INDEX idx_champions_set_cost ON champions (set_number, cost);

-- Bảng trung gian N-N giữa Tướng và Tộc/Hệ (Khóa chính kép)
CREATE TABLE champion_traits
(
    champion_id BIGINT NOT NULL REFERENCES champions (id) ON DELETE CASCADE,
    trait_id    BIGINT NOT NULL REFERENCES traits (id) ON DELETE CASCADE,
    PRIMARY KEY (champion_id, trait_id)
);

-- Bảng Trang bị (có khóa ngoại tự tham chiếu cho công thức 2 mảnh ghép)
CREATE TABLE items
(
    id                  BIGSERIAL PRIMARY KEY,
    set_number          INT          NOT NULL,
    api_name            VARCHAR(100) NOT NULL,
    name_vi             VARCHAR(150) NOT NULL,
    name_en             VARCHAR(150) NOT NULL,
    category            VARCHAR(30)  NOT NULL,
    is_craftable_emblem BOOLEAN      NOT NULL DEFAULT FALSE,
    component_1_id      BIGINT REFERENCES items (id),
    component_2_id      BIGINT REFERENCES items (id),
    emblem_trait_id     BIGINT REFERENCES traits (id),
    base_stats          JSONB        NOT NULL DEFAULT '{}'::jsonb,
    description_vi      TEXT,
    description_en      TEXT,
    icon_url            VARCHAR(500),
    CONSTRAINT uk_items_set_api_name UNIQUE (set_number, api_name)
);

CREATE INDEX idx_items_set_category ON items (set_number, category);

CREATE TABLE augments
(
    id                  BIGSERIAL PRIMARY KEY,
    set_number          INT          NOT NULL,
    api_name            VARCHAR(120) NOT NULL,
    name_vi             VARCHAR(150) NOT NULL,
    name_en             VARCHAR(150) NOT NULL,
    augment_tier        VARCHAR(20)  NOT NULL,
    category            VARCHAR(30),
    associated_trait_id BIGINT REFERENCES traits (id),
    description_vi      TEXT,
    description_en      TEXT,
    icon_url            VARCHAR(500),
    CONSTRAINT uk_augments_set_api_name UNIQUE (set_number, api_name)
);

CREATE INDEX idx_augments_set_tier ON augments (set_number, augment_tier);