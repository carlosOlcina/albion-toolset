CREATE TABLE specs
(
    id          UUID     DEFAULT gen_random_uuid(),
    family_id   UUID NOT NULL REFERENCES item_families (id),
    tier        SMALLINT,
    focus_bonus SMALLINT DEFAULT 250,
    other_bonus SMALLINT DEFAULT 30,
    level_max   SMALLINT DEFAULT 100
);


CREATE INDEX idx_specs_user ON specs(user_id);
CREATE INDEX idx_specs_family ON specs(family_id);
