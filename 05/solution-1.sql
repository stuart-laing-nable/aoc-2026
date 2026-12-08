

CREATE FUNCTION c05_push_button(result INTEGER, button_id INTEGER)
  RETURNS INTEGER
  LANGUAGE plpgsql
AS
$$
DECLARE button_action VARCHAR;
DECLARE button_value_1 CHAR;
DECLARE button_value_2 CHAR;
DECLARE result_length integer = LENGTH(result::VARCHAR);
BEGIN
button_action = (SELECT action FROM c05_button b WHERE b.button_id = c05_push_button.button_id);
button_value_1 = (SELECT value_1 FROM c05_button b WHERE b.button_id = c05_push_button.button_id);
button_value_2 = (SELECT value_2 FROM c05_button b WHERE b.button_id = c05_push_button.button_id);

IF button_action = 'OCT' THEN
    return TO_OCT(result)::INTEGER;

ELSIF button_action = 'BKSP' THEN
    IF result = 0 OR result_length = 1 THEN
        RETURN 0;
    END IF;

    result = LEFT(result::VARCHAR, result_length - 1)::INTEGER;

ELSIF button_action = 'DIV' THEN
    result = FLOOR(result / button_value_1::DECIMAL);

ELSIF button_action = 'TRANS' THEN
    result = REPLACE(result::VARCHAR, button_value_1, button_value_2)::INTEGER;

ELSIF button_action = 'MUL' THEN
    result = result * button_value_1::INTEGER;

ELSIF button_action = 'APP' THEN
    IF result = 0 THEN
        RETURN button_value_1::INTEGER;
    END IF;

    result = (result::VARCHAR || button_value_1::INTEGER)::INTEGER;

END IF;

RETURN result;
END;
$$;


CREATE FUNCTION c05_calculate_pushes(button_id_1 INTEGER, button_id_2 INTEGER, button_id_3 INTEGER)
  RETURNS INTEGER
  LANGUAGE plpgsql
AS
$$
DECLARE result INTEGER := 0;
BEGIN
result = c05_push_button(result, button_id_1);
result = c05_push_button(result, button_id_2);
result = c05_push_button(result, button_id_3);
return result;
END;
$$;


CREATE TABLE c05_button_iteration (
    button_iteration_id SERIAL PRIMARY KEY,
    button_id_1 integer NOT NULL,
    button_id_2 integer NOT NULL,
    button_id_3 integer NOT NULL,
    result integer
);


-- button_id_1 is not pressing a button, so we filter out the situations where that makes no sense (e.g. no press, press, no press)
INSERT INTO c05_button_iteration(button_id_1, button_id_2, button_id_3)
SELECT b1.button_id, b2.button_id, b3.button_id
FROM c05_button b1
CROSS JOIN c05_button b2
CROSS JOIN c05_button b3
WHERE NOT (b1.button_id = 1 AND (b2.button_id != 1 OR b3.button_id != 1))
AND NOT (b2.button_id = 1 AND b3.button_id != 1);


UPDATE c05_button_iteration
SET result = c05_calculate_pushes(button_id_1, button_id_2, button_id_3);


COPY (
    SELECT SUM(DISTINCT(result)) FROM c05_button_iteration
)
TO '/2026/05/solution-1.txt';