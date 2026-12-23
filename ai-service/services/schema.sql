CREATE EXTENSION IF NOT EXISTS vector;

CREATE TABLE IF NOT EXISTS users (
    id            text PRIMARY KEY,
    name          text NOT NULL,
    email         text NOT NULL UNIQUE,
    password_hash text NOT NULL,
    role          text NOT NULL CHECK (role IN ('candidate', 'recruiter')),
    created_at    timestamptz NOT NULL DEFAULT now()
);

-- Only the SHA-256 of a token is stored. Deleting the row signs the user out.
CREATE TABLE IF NOT EXISTS sessions (
    token_hash text PRIMARY KEY,
    user_id    text NOT NULL REFERENCES users ON DELETE CASCADE,
    expires_at timestamptz NOT NULL
);

CREATE TABLE IF NOT EXISTS login_attempts (
    email        text NOT NULL,
    attempted_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS login_attempts_email ON login_attempts (email, attempted_at);

CREATE TABLE IF NOT EXISTS offers (
    id          text PRIMARY KEY,
    owner_id    text NOT NULL REFERENCES users ON DELETE CASCADE,
    title       text NOT NULL,
    company     text NOT NULL,
    location    text NOT NULL,
    contract    text NOT NULL,
    remote      boolean NOT NULL,
    description text NOT NULL,
    data        jsonb NOT NULL,          -- full output of extraire_offre
    created_at  timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS cvs (
    id         text PRIMARY KEY,
    user_id    text NOT NULL REFERENCES users ON DELETE CASCADE,
    name       text NOT NULL,
    size       integer NOT NULL,
    pdf        bytea NOT NULL,           -- the uploaded file itself
    data       jsonb NOT NULL,           -- full output of extraire_cv
    created_at timestamptz NOT NULL DEFAULT now()
);

-- One row per distinct skill name and embedding model.
-- 384 = paraphrase-multilingual-MiniLM-L12-v2. Another model may need another size.
CREATE TABLE IF NOT EXISTS skills (
    id        serial PRIMARY KEY,
    model     text NOT NULL,
    name      text NOT NULL,
    embedding vector(384) NOT NULL,
    UNIQUE (model, name)
);

CREATE TABLE IF NOT EXISTS cv_skills (
    cv_id    text NOT NULL REFERENCES cvs ON DELETE CASCADE,
    skill_id integer NOT NULL REFERENCES skills,
    level    text,
    years    real,
    PRIMARY KEY (cv_id, skill_id)
);

CREATE TABLE IF NOT EXISTS offer_skills (
    offer_id  text NOT NULL REFERENCES offers ON DELETE CASCADE,
    skill_id  integer NOT NULL REFERENCES skills,
    level     text,
    mandatory boolean,
    weight    real,
    PRIMARY KEY (offer_id, skill_id)
);

CREATE TABLE IF NOT EXISTS matches (
    id             text PRIMARY KEY,
    user_id        text NOT NULL REFERENCES users ON DELETE CASCADE,
    offer_id       text REFERENCES offers ON DELETE SET NULL,
    cv_id          text REFERENCES cvs ON DELETE SET NULL,
    title          text NOT NULL,
    company        text NOT NULL,
    cv_name        text NOT NULL,
    is_application boolean NOT NULL,
    status         text CHECK (status IN ('underReview', 'shortlisted', 'rejected')),
    message        text NOT NULL DEFAULT '',
    score          real NOT NULL,
    result         jsonb NOT NULL,
    created_at     timestamptz NOT NULL DEFAULT now()
);
CREATE UNIQUE INDEX IF NOT EXISTS one_application
    ON matches (user_id, offer_id) WHERE is_application;

-- Cache: offers and CVs never change once created.
CREATE TABLE IF NOT EXISTS match_previews (
    cv_id    text NOT NULL REFERENCES cvs ON DELETE CASCADE,
    offer_id text NOT NULL REFERENCES offers ON DELETE CASCADE,
    result   jsonb NOT NULL,
    PRIMARY KEY (cv_id, offer_id)
);

CREATE TABLE IF NOT EXISTS notifications (
    id         text PRIMARY KEY,
    user_id    text NOT NULL REFERENCES users ON DELETE CASCADE,
    kind       text NOT NULL,
    title      text NOT NULL,
    body       text NOT NULL,
    is_read    boolean NOT NULL DEFAULT false,
    created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS learning_progress (
    match_id text NOT NULL REFERENCES matches ON DELETE CASCADE,
    item     text NOT NULL,
    PRIMARY KEY (match_id, item)
);

CREATE TABLE IF NOT EXISTS formations (
    competence text NOT NULL,
    position   integer NOT NULL,
    action     jsonb NOT NULL,
    PRIMARY KEY (competence, position)
);
