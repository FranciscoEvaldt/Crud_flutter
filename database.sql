CREATE TABLE IF NOT EXISTS cadastro (
    id SERIAL PRIMARY KEY,
    nome VARCHAR(255) NOT NULL CHECK (trim(nome) <> ''),
    numero INTEGER NOT NULL CHECK (numero > 0),
    UNIQUE (numero)
);

CREATE TABLE IF NOT EXISTS log_operacoes (
    id SERIAL PRIMARY KEY,
    datahora TIMESTAMP NOT NULL DEFAULT NOW(),
    operacao VARCHAR(10) NOT NULL CHECK (operacao IN ('INSERT','UPDATE','DELETE')),
    cadastro_id INTEGER REFERENCES cadastro(id)
);


CREATE OR REPLACE FUNCTION log_cadastro_insert()
RETURNS trigger AS $$
BEGIN
    INSERT INTO log_operacoes (operacao, cadastro_id)
    VALUES ('INSERT', NEW.id);

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;


CREATE OR REPLACE FUNCTION log_cadastro_update()
RETURNS trigger AS $$
BEGIN
    INSERT INTO log_operacoes (operacao, cadastro_id)
    VALUES ('UPDATE', NEW.id);

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;


CREATE OR REPLACE FUNCTION log_cadastro_delete()
RETURNS trigger AS $$
BEGIN
    INSERT INTO log_operacoes (operacao, cadastro_id)
    VALUES ('DELETE', OLD.id);

    RETURN OLD;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_cadastro_insert
AFTER INSERT ON cadastro
FOR EACH ROW
EXECUTE FUNCTION log_cadastro_insert();

CREATE TRIGGER trg_cadastro_update
AFTER UPDATE ON cadastro
FOR EACH ROW
EXECUTE FUNCTION log_cadastro_update();

CREATE TRIGGER trg_cadastro_delete
AFTER DELETE ON cadastro
FOR EACH ROW
EXECUTE FUNCTION log_cadastro_delete();
