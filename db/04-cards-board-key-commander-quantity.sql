-- CARDS: allow one card in several boards, add a commander board, require positive quantity --
--
-- 1. The primary key was (deck_id, scryfall_id), so a card could not sit in both the
--    main deck and the sideboard. The board is now part of the key.
-- 2. Commander decks had nowhere to mark the commander(s). 'commander' is added as a
--    board, so partner commanders are simply two rows with board = 'commander'.
-- 3. quantity had no lower bound. It must now be at least 1 (remove the row instead of
--    storing 0).
--
-- Safe to run on a database created from 01-03, empty or not.

ALTER TYPE card_board ADD VALUE IF NOT EXISTS 'commander';

DELETE FROM cards WHERE quantity < 1;

ALTER TABLE cards DROP CONSTRAINT IF EXISTS cards_pkey;
ALTER TABLE cards ADD CONSTRAINT cards_pkey PRIMARY KEY (deck_id, scryfall_id, board);

ALTER TABLE cards DROP CONSTRAINT IF EXISTS cards_quantity_positive;
ALTER TABLE cards ADD CONSTRAINT cards_quantity_positive CHECK (quantity > 0);
