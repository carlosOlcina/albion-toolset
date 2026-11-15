CREATE TYPE roles AS ENUM('admin', 'user');
CREATE TYPE servers AS ENUM('America', 'Europe', 'Asia');
CREATE TYPE languages AS ENUM('es', 'en');

CREATE TABLE users
(
    id                   UUID PRIMARY KEY default gen_random_uuid(),
    email                VARCHAR(100) NOT NULL UNIQUE,
    password             VARCHAR(255) NOT NULL,
    role                 roles            DEFAULT 'user',
    character_name       VARCHAR(50),
    server               servers      NOT NULL,
    language             languages    NOT NULL,
    has_premium          BOOLEAN          DEFAULT FALSE,
    use_focus_by_default BOOLEAN          DEFAULT FALSE,
    created_at           TIMESTAMPTZ      DEFAULT now(),
    updated_at           TIMESTAMPTZ      DEFAULT now()
);

CREATE INDEX idx_users_server ON users(server);
CREATE INDEX idx_users_language ON users(language);
