# Decksmith Database

This repository contains the PostgreSQL schema for a Magic: The Gathering deck builder application.  
It is designed to be used with Scryfall as the external card data source.

---

## Overview

This database stores:

- Users 
    - Stores account data
    - One user may have many decks
- Decks
    - Belongs to a user
    - Supports Commander and Pauper formats
- Cards
    - Join table between decks and Scryfall API
- Tags
    - Per-deck labels (e.g. Ramp, Removal) that can be put on the cards of that deck

Card data is NOT stored locally.  
Instead, cards are referenced via the Scryfall API using `scryfall_id`.

---

## Getting Started

### Start the Database
```bash
docker compose up -d
```

### Stop the Database
```bash
docker compose down
```

### Fully Reset Database (Including Data)
```bash
docker compose down -v
```

---

## Table Structure

### users

| Column         | Type         | Constraints                          | Description |
|----------------|-------------|--------------------------------------|-------------|
| id             | SERIAL       | PRIMARY KEY                          | User ID |
| name           | VARCHAR(100) | NOT NULL                             | Display Name |
| username       | VARCHAR(50)  | UNIQUE, NOT NULL                     | Username |
| email          | VARCHAR(255) | UNIQUE, NOT NULL                     | Email Address |
| password_hash  | TEXT         | NULL                                 | Hashed password; NULL for Google-only accounts |
| created_at     | TIMESTAMPTZ  | NOT NULL DEFAULT NOW()                        | Account Creation Time |
| google_sub     | TEXT         | UNIQUE, NULL                         | Google account id, set after Google sign-in |

Emails are unique ignoring case (`users_email_lower_key`), and every user must have a password or a
Google account (`users_has_login`).

### decks

| Column       | Type         | Constraints                                  | Description |
|--------------|-------------|----------------------------------------------|-------------|
| id           | SERIAL       | PRIMARY KEY                                  | Deck ID |
| user_id      | INT          | NOT NULL, FK → users(id) ON DELETE CASCADE   | Owner of Deck |
| title        | TEXT         | NOT NULL                                     | Deck Name |
| description  | TEXT         | NULL                                         | Optional Description |
| primer       | TEXT         | NULL                                         | Deck Primer |
| format       | deck_format  | NOT NULL                                     | commander / pauper |
| created_at   | TIMESTAMPTZ  | NOT NULL DEFAULT NOW()                                | Creation Time |
| updated_at   | TIMESTAMPTZ  | NOT NULL DEFAULT NOW()                                | Last Update Time |

### cards

| Column        | Type        | Constraints                                      | Description |
|---------------|------------|--------------------------------------------------|-------------|
| deck_id       | INT         | NOT NULL, FK → decks(id) ON DELETE CASCADE       | Deck Reference |
| scryfall_id   | UUID        | NOT NULL                                         | Card Collector ID (Scryfall) |
| quantity      | INT         | NOT NULL DEFAULT 1, CHECK (quantity > 0)         | Number of Copies |
| board         | card_board  | NOT NULL DEFAULT 'main'                          | commander / main / sideboard / considering |

Primary key: `(deck_id, scryfall_id, board)`, so the same card can appear in more than one board
(for example 2 in main and 1 in sideboard). Commander decks store their commander(s) as rows with
`board = 'commander'`.

### deck_tags

| Column      | Type        | Constraints                                   | Description |
|-------------|-------------|-----------------------------------------------|-------------|
| id          | SERIAL      | PRIMARY KEY                                   | Tag ID |
| deck_id     | INT         | NOT NULL, FK → decks(id) ON DELETE CASCADE    | Deck the tag belongs to |
| name        | VARCHAR(50) | NOT NULL, not blank                           | Tag name |
| created_at  | TIMESTAMPTZ | NOT NULL DEFAULT NOW()                        | Creation Time |

Tag names are unique within a deck, ignoring case (`UNIQUE (deck_id, lower(name))`).

### card_tags

| Column       | Type | Constraints                                       | Description |
|--------------|------|---------------------------------------------------|-------------|
| tag_id       | INT  | NOT NULL, FK → deck_tags(id) ON DELETE CASCADE    | Tag |
| scryfall_id  | UUID | NOT NULL                                          | Tagged card (Scryfall) |

Primary key: `(tag_id, scryfall_id)`. A tag applies to the card in its deck whatever board it is in.

---

## Migrations

Scripts in `db/` run in name order, but only when the data volume is first created.
To apply a newer script to an existing database:

```bash
docker exec -i postgres-db psql -U admin -d mydb < db/04-cards-board-key-commander-quantity.sql
docker exec -i postgres-db psql -U admin -d mydb < db/05-users-auth.sql
docker exec -i postgres-db psql -U admin -d mydb < db/06-deck-tags.sql
```

When the whole app runs from decksmith-backend's `./run.sh`, the database container is
`decksmith-dev-db-1` or `decksmith-prod-db-1` and the database is `decksmith`:

```bash
docker exec -i decksmith-dev-db-1 psql -U admin -d decksmith < db/05-users-auth.sql
docker exec -i decksmith-dev-db-1 psql -U admin -d decksmith < db/06-deck-tags.sql
```

Decks created before logins existed belong to the placeholder `default` user. To move them to your
account after signing up:

```sql
UPDATE decks SET user_id = (SELECT id FROM users WHERE email = 'you@example.com')
WHERE user_id = (SELECT id FROM users WHERE username = 'default');
```