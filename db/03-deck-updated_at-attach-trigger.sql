-- DECKS updated_at ATTACH TRIGGER --
CREATE TRIGGER trg_decks_updated_at
BEFORE UPDATE ON decks
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();
