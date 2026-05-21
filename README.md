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
| password_hash  | TEXT         | NOT NULL                             | Hashed Password |
| created_at     | TIMESTAMP    | DEFAULT NOW()                        | Account Creation Time |

### decks

| Column       | Type         | Constraints                                  | Description |
|--------------|-------------|----------------------------------------------|-------------|
| id           | SERIAL       | PRIMARY KEY                                  | Deck ID |
| user_id      | INT          | NOT NULL, FK → users(id) ON DELETE CASCADE   | Owner of Deck |
| title        | TEXT         | NOT NULL                                     | Deck Name |
| description  | TEXT         | NULL                                         | Optional Description |
| primer       | TEXT         | NULL                                         | Deck Primer |
| format       | deck_format  | NOT NULL                                     | commander / pauper |
| created_at   | TIMESTAMP    | DEFAULT NOW()                                | Creation Time |
| updated_at   | TIMESTAMP    | DEFAULT NOW()                                | Last Update Time |

### cards

| Column        | Type        | Constraints                                      | Description |
|---------------|------------|--------------------------------------------------|-------------|
| deck_id       | INT         | NOT NULL, FK → decks(id) ON DELETE CASCADE       | Deck Reference |
| scryfall_id   | UUID        | NOT NULL                                         | Card Collector ID (Scryfall) |
| quantity      | INT         | NOT NULL DEFAULT 1                               | Number of Copies |
| board         | card_board  | NOT NULL DEFAULT 'main'                          | main / sideboard / considering |