-- Trigger

DROP TABLE IF EXISTS logs_consulta;
DROP TRIGGER IF EXISTS tri_log_consulta ON consulta;
DROP FUNCTION IF EXISTS gera_log_consulta();

CREATE TABLE IF NOT EXISTS logs_consulta (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    data_alteracao TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    alteracao VARCHAR(10) NOT NULL CHECK (alteracao IN ('INSERT', 'UPDATE', 'DELETE')),

    id_consulta_old INTEGER,
    id_animal_old INTEGER,
    id_veterinario_old INTEGER,
    data_hora_old TIMESTAMP,
    status_old VARCHAR(10),
    observacoes_old VARCHAR(200),

    id_consulta_new INTEGER,
    id_animal_new INTEGER,
    id_veterinario_new INTEGER,
    data_hora_new TIMESTAMP,
    status_new VARCHAR(10),
    observacoes_new VARCHAR(200)
);


CREATE OR REPLACE FUNCTION gera_log_consulta()
RETURNS TRIGGER AS
$$
BEGIN
    IF TG_OP = 'INSERT' THEN
        INSERT INTO logs_consulta (
            alteracao,
            data_alteracao,
            id_consulta_new,
            id_animal_new,
            id_veterinario_new,
            data_hora_new,
            status_new,
            observacoes_new
        ) VALUES (
            TG_OP,
            NOW(),
            NEW.id_consulta,
            NEW.id_animal,
            NEW.id_veterinario,
            NEW.data_hora,
            NEW.status,
            NEW.observacoes
        );

        RAISE NOTICE 'Insert no log concluído com sucesso!';
        RETURN NEW;

    ELSIF TG_OP = 'UPDATE' THEN
        INSERT INTO logs_consulta (
            alteracao,
            data_alteracao,
            id_consulta_old,
            id_animal_old,
            id_veterinario_old,
            data_hora_old,
            status_old,
            observacoes_old,
            id_consulta_new,
            id_animal_new,
            id_veterinario_new,
            data_hora_new,
            status_new,
            observacoes_new
        ) VALUES (
            TG_OP,
            NOW(),
            OLD.id_consulta,
            OLD.id_animal,
            OLD.id_veterinario,
            OLD.data_hora,
            OLD.status,
            OLD.observacoes,
            NEW.id_consulta,
            NEW.id_animal,
            NEW.id_veterinario,
            NEW.data_hora,
            NEW.status,
            NEW.observacoes
        );

        RAISE NOTICE 'Update no log concluído com sucesso!';
        RETURN NEW;

    ELSIF TG_OP = 'DELETE' THEN
        INSERT INTO logs_consulta (
            alteracao,
            data_alteracao,
            id_consulta_old,
            id_animal_old,
            id_veterinario_old,
            data_hora_old,
            status_old,
            observacoes_old
        ) VALUES (
            TG_OP,
            NOW(),
            OLD.id_consulta,
            OLD.id_animal,
            OLD.id_veterinario,
            OLD.data_hora,
            OLD.status,
            OLD.observacoes
        );

        RAISE NOTICE 'Delete no log concluído com sucesso!';
        RETURN OLD;
    END IF;

    RETURN NULL;
END;
$$ LANGUAGE plpgsql;


-- Criar a TRIGGER para vincular à tabela consulta.
CREATE OR REPLACE TRIGGER tri_log_consulta
AFTER INSERT OR UPDATE OR DELETE ON consulta
FOR EACH ROW
EXECUTE FUNCTION gera_log_consulta();


INSERT INTO consulta (
    id_animal,
    id_veterinario,
    data_hora,
    status,
    observacoes
) VALUES (
    10,
    3,
    '2026-12-10 09:00',
    'Agendada',
    'Consulta de teste'
);

SELECT * FROM logs_consulta;


UPDATE consulta
SET status = 'Realizada'
WHERE observacoes = 'Consulta de teste';

SELECT * FROM logs_consulta;


DELETE FROM consulta
WHERE observacoes = 'Consulta de teste';

SELECT * FROM logs_consulta;


SELECT
    id,
    alteracao,
    status_old,
    status_new,
    data_alteracao
FROM logs_consulta;


ALTER TABLE consulta
DISABLE TRIGGER tri_log_consulta;
