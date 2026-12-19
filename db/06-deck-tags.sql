-- TAGS: per-deck labels for cards (e.g. "Ramp", "Removal", "Win condition") --
--
-- Tags belong to a deck, so each deck has its own set. Names are unique within a deck,
-- ignoring case. A tag is attached to a card (by scryfall_id) in that deck, whatever
-- board the card is in, so moving a card from main to sideboard keeps its tags.
--
-- Safe to run on a database created from 01-05.

CREATE TABLE IF NOT EXISTS deck_tags (
    id SERIAL PRIMARY KEY,
    deck_id INT NOT NULL REFERENCES decks(id) ON DELETE CASCADE,
    name VARCHAR(50) NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CONSTRAINT deck_tags_name_not_blank CHECK (btrim(name) <> '')
);
CREATE UNIQUE INDEX IF NOT EXISTS idx_deck_tags_deck_name ON deck_tags (deck_id, lower(name));

CREATE TABLE IF NOT EXISTS card_tags (
    tag_id INT NOT NULL REFERENCES deck_tags(id) ON DELETE CASCADE,
    scryfall_id UUID NOT NULL,
    PRIMARY KEY (tag_id, scryfall_id)
);
CREATE INDEX IF NOT EXISTS idx_card_tags_scryfall_id ON card_tags (scryfall_id);
