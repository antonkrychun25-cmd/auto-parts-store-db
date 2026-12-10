CREATE OR REPLACE FUNCTION system_versioning_trigger()
RETURNS TRIGGER AS $$
BEGIN
    IF (TG_OP = 'UPDATE') THEN
        OLD."ValidTo" := CURRENT_TIMESTAMP;
        EXECUTE format('INSERT INTO %I_history SELECT ($1).*', TG_TABLE_NAME) USING OLD;
        NEW."ValidFrom" := CURRENT_TIMESTAMP;
        NEW."ValidTo" := '9999-12-31 23:59:59.999999'::timestamp;
        RETURN NEW;
    ELSIF (TG_OP = 'DELETE') THEN
        OLD."ValidTo" := CURRENT_TIMESTAMP;
        EXECUTE format('INSERT INTO %I_history SELECT ($1).*', TG_TABLE_NAME) USING OLD;
        RETURN OLD;
    END IF;
    RETURN NULL;
END;
$$ LANGUAGE plpgsql;

ALTER TABLE parts ADD COLUMN IF NOT EXISTS
    "ValidFrom" TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP;
ALTER TABLE parts ADD COLUMN IF NOT EXISTS
    "ValidTo" TIMESTAMP NOT NULL DEFAULT '9999-12-31 23:59:59.999999'::timestamp;

CREATE TABLE IF NOT EXISTS parts_history (LIKE parts);

DROP TRIGGER IF EXISTS tr_parts_system_versioning ON parts;
CREATE TRIGGER tr_parts_system_versioning
    BEFORE UPDATE OR DELETE ON parts
    FOR EACH ROW EXECUTE FUNCTION system_versioning_trigger();

ALTER TABLE orders ADD COLUMN IF NOT EXISTS
    "ValidFrom" TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP;
ALTER TABLE orders ADD COLUMN IF NOT EXISTS
    "ValidTo" TIMESTAMP NOT NULL DEFAULT '9999-12-31 23:59:59.999999'::timestamp;

CREATE TABLE IF NOT EXISTS orders_history (LIKE orders);

DROP TRIGGER IF EXISTS tr_orders_system_versioning ON orders;
CREATE TRIGGER tr_orders_system_versioning
    BEFORE UPDATE OR DELETE ON orders
    FOR EACH ROW EXECUTE FUNCTION system_versioning_trigger();

ALTER TABLE parts DROP CONSTRAINT IF EXISTS ck_parts_article_number_format;
ALTER TABLE parts ADD CONSTRAINT ck_parts_article_number_format
    CHECK (article_number ~ '^[A-Z0-9/-]{3,20}$');
