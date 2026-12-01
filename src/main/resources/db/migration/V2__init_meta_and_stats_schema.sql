-- =========================================================
-- V2: Meta Comps (TFT Academy) & Patch Stats (tactics.tools)
-- =========================================================

-- 1. Bảng Đội hình Meta (Mẫu đại diện nhóm Meta)
CREATE TABLE comps
(
    id                  BIGSERIAL PRIMARY KEY,
    patch_id            BIGINT       NOT NULL REFERENCES patches (id) ON DELETE CASCADE,
    slug                VARCHAR(120) NOT NULL,
    name_vi             VARCHAR(150) NOT NULL,
    name_en             VARCHAR(150) NOT NULL,
    tier                CHAR(1)      NOT NULL CHECK (tier IN ('S', 'A', 'B', 'C')),
    tier_rank           INT          NOT NULL DEFAULT 100,
    playstyle           VARCHAR(30)  NOT NULL,
    difficulty          VARCHAR(20)  NOT NULL DEFAULT 'MEDIUM',
    when_to_play_vi     TEXT,
    when_to_play_en     TEXT,
    early_game_notes_vi TEXT,
    early_game_notes_en TEXT,
    tips_vi             TEXT,
    tips_en             TEXT,
    carousel_priority   JSONB        NOT NULL DEFAULT '[]'::jsonb,
    avg_placement       NUMERIC(4, 2),
    top4_rate           NUMERIC(5, 2),
    win_rate            NUMERIC(5, 2),
    play_rate           NUMERIC(5, 2),
    is_published        BOOLEAN      NOT NULL DEFAULT TRUE,
    updated_at          TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
    CONSTRAINT uk_comps_patch_slug UNIQUE (patch_id, slug)
);

CREATE INDEX idx_comps_patch_tier ON comps (patch_id, tier, tier_rank);

-- Bảng comp_units
CREATE TABLE comp_units
(
    id          BIGSERIAL PRIMARY KEY,
    comp_id     BIGINT      NOT NULL REFERENCES comps (id) ON DELETE CASCADE,
    champion_id BIGINT      NOT NULL REFERENCES champions (id),
    board_phase VARCHAR(10) NOT NULL DEFAULT 'LATE' CHECK (board_phase IN ('EARLY', 'MID', 'LATE')),
    hex_row     SMALLINT    NOT NULL CHECK (hex_row BETWEEN 0 AND 3),
    hex_col     SMALLINT    NOT NULL CHECK (hex_col BETWEEN 0 AND 6),
    star_level  SMALLINT    NOT NULL DEFAULT 2 CHECK (star_level BETWEEN 1 AND 3),
    is_carry    BOOLEAN     NOT NULL DEFAULT FALSE,
    is_core     BOOLEAN     NOT NULL DEFAULT TRUE,
    CONSTRAINT uk_comp_units_hex UNIQUE (comp_id, board_phase, hex_row, hex_col)
);

CREATE INDEX idx_comp_units_champ ON comp_units (champion_id);

CREATE TABLE comp_unit_items
(
    comp_unit_id BIGINT   NOT NULL REFERENCES comp_units (id) ON DELETE CASCADE,
    slot_order   SMALLINT NOT NULL CHECK (slot_order BETWEEN 1 AND 3),
    item_id      BIGINT   NOT NULL REFERENCES items (id),
    PRIMARY KEY (comp_unit_id, slot_order)
);

CREATE TABLE comp_augments
(
    comp_id    BIGINT      NOT NULL REFERENCES comps (id) ON DELETE CASCADE,
    augment_id BIGINT      NOT NULL REFERENCES augments (id),
    priority   VARCHAR(20) NOT NULL DEFAULT 'RECOMMENDED' CHECK (priority IN ('BIS', 'RECOMMENDED', 'SITUATIONAL')),
    PRIMARY KEY (comp_id, augment_id)
);

CREATE TABLE champion_stats
(
    id                       BIGSERIAL PRIMARY KEY,
    patch_id                 BIGINT        NOT NULL REFERENCES patches (id) ON DELETE CASCADE,
    rank_tier                VARCHAR(20)   NOT NULL DEFAULT 'DIAMOND_PLUS',
    champion_id              BIGINT        NOT NULL REFERENCES champions (id),
    star_level               SMALLINT      NOT NULL DEFAULT 0 CHECK (star_level BETWEEN 0 AND 3),
    calculated_tier          CHAR(1),
    curated_tier             CHAR(1),
    games_count              INT           NOT NULL DEFAULT 0,
    play_rate                NUMERIC(5, 2) NOT NULL,
    avg_placement            NUMERIC(4, 2) NOT NULL,
    top4_rate                NUMERIC(5, 2) NOT NULL,
    win_rate                 NUMERIC(5, 2) NOT NULL,
    three_star_rate          NUMERIC(5, 2),
    three_star_avg_placement NUMERIC(4, 2),
    placement_distribution   JSONB         NOT NULL DEFAULT '[]'::jsonb,
    star_distribution        JSONB         NOT NULL DEFAULT '{}'::jsonb,
    CONSTRAINT uk_champion_stats_unique UNIQUE (patch_id, rank_tier, champion_id, star_level)
);

CREATE INDEX idx_champ_stats_lookup ON champion_stats (patch_id, rank_tier, star_level, avg_placement);

CREATE TABLE item_stats
(
    id                     BIGSERIAL PRIMARY KEY,
    patch_id               BIGINT        NOT NULL REFERENCES patches (id) ON DELETE CASCADE,
    rank_tier              VARCHAR(20)   NOT NULL DEFAULT 'DIAMOND_PLUS',
    item_id                BIGINT        NOT NULL REFERENCES items (id),
    calculated_tier        CHAR(1),
    curated_tier           CHAR(1),
    games_count            INT           NOT NULL DEFAULT 0,
    play_rate              NUMERIC(5, 2) NOT NULL,
    avg_placement          NUMERIC(4, 2) NOT NULL,
    delta                  NUMERIC(4, 2),
    top4_rate              NUMERIC(5, 2) NOT NULL,
    win_rate               NUMERIC(5, 2) NOT NULL,
    placement_distribution JSONB         NOT NULL DEFAULT '[]'::jsonb,
    CONSTRAINT uk_item_stats_unique UNIQUE (patch_id, rank_tier, item_id)
);

CREATE INDEX idx_item_stats_lookup ON item_stats (patch_id, rank_tier, avg_placement);

-- 7. Bảng thống kê 2 chiều Tướng <-> Đồ (Mẫu đại diện nhóm Stats)
CREATE TABLE champion_item_stats
(
    id                    BIGSERIAL PRIMARY KEY,
    patch_id              BIGINT        NOT NULL REFERENCES patches (id) ON DELETE CASCADE,
    rank_tier             VARCHAR(20)   NOT NULL DEFAULT 'DIAMOND_PLUS',
    champion_id           BIGINT        NOT NULL REFERENCES champions (id),
    item_id               BIGINT        NOT NULL REFERENCES items (id),
    star_level            SMALLINT      NOT NULL DEFAULT 0 CHECK (star_level BETWEEN 0 AND 3),
    calculated_tier       CHAR(1),
    curated_tier          CHAR(1),
    is_recommended_holder BOOLEAN       NOT NULL DEFAULT FALSE,
    games_count           INT           NOT NULL DEFAULT 0,
    play_rate             NUMERIC(5, 2) NOT NULL,
    avg_placement         NUMERIC(4, 2) NOT NULL,
    delta                 NUMERIC(4, 2) NOT NULL,
    top4_rate             NUMERIC(5, 2) NOT NULL,
    win_rate              NUMERIC(5, 2) NOT NULL,
    CONSTRAINT uk_cis_unique UNIQUE (patch_id, rank_tier, champion_id, item_id, star_level)
);

CREATE INDEX idx_cis_by_champ ON champion_item_stats (patch_id, rank_tier, champion_id, star_level, delta);
CREATE INDEX idx_cis_by_item ON champion_item_stats (patch_id, rank_tier, item_id, star_level, delta);

CREATE TABLE augment_stats
(
    id              BIGSERIAL PRIMARY KEY,
    patch_id        BIGINT        NOT NULL REFERENCES patches(id) ON DELETE CASCADE,
    rank_tier       VARCHAR(20)   NOT NULL DEFAULT 'DIAMOND_PLUS',
    augment_id      BIGINT        NOT NULL REFERENCES augments(id),
    calculated_tier CHAR(1),
    curated_tier    CHAR(1),
    games_count     INT           NOT NULL DEFAULT 0,
    play_rate       NUMERIC(5, 2) NOT NULL,
    avg_placement   NUMERIC(4, 2) NOT NULL,
    avg_stage_2_1   NUMERIC(4, 2),
    avg_stage_3_2   NUMERIC(4, 2),
    avg_stage_4_2   NUMERIC(4, 2),
    top4_rate       NUMERIC(5, 2) NOT NULL,
    win_rate        NUMERIC(5, 2) NOT NULL,
    CONSTRAINT uk_augment_stats_unique UNIQUE (patch_id, rank_tier, augment_id)
);

CREATE INDEX idx_aug_stats_lookup ON augment_stats(patch_id, rank_tier, avg_placement);