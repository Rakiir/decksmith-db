-- USERS --
CREATE TABLE users (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    username VARCHAR(50) UNIQUE NOT NULL,
    email VARCHAR(255) UNIQUE NOT NULL,
    password_hash TEXT NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- DECK --
CREATE TYPE deck_format AS ENUM ('commander', 'pauper');
CREATE TABLE decks (
    id SERIAL PRIMARY KEY,
    user_id INT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    title TEXT NOT NULL,
    description TEXT,
    primer TEXT,
    format deck_format NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- CARDS --
CREATE TYPE card_board AS ENUM('main', 'sideboard', 'considering');
CREATE TABLE cards (
    deck_id INT NOT NULL,
    scryfall_id UUID NOT NULL,
    quantity INT NOT NULL DEFAULT 1,
    board card_board NOT NULL DEFAULT 'main',
    PRIMARY KEY (deck_id, scryfall_id),
    FOREIGN KEY (deck_id) REFERENCES decks(id) ON DELETE CASCADE
);
CREATE INDEX idx_cards_deck_id ON cards(deck_id);
