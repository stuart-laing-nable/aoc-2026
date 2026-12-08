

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


CREATE TABLE c05_found_number (
    parent_number integer NOT NULL,
    button_id integer NOT NULL,
    number integer NOT NULL
);


CREATE TABLE c05_numbers_to_check (
    number integer NOT NULL
);


CREATE FUNCTION c05_press_all_buttons(number INTEGER, depth INTEGER)
    RETURNS bool
    LANGUAGE plpgsql
AS
$$
DECLARE button_id integer;
DECLARE new_number integer;
BEGIN

DELETE FROM c05_numbers_to_check ntc WHERE ntc.number = c05_press_all_buttons.number;

IF LENGTH(number::VARCHAR) > 4 THEN
    -- Dead end
    RETURN false;
END IF;

IF (SELECT COUNT(*) FROM c05_found_number WHERE parent_number = c05_press_all_buttons.number) > 0 THEN
    -- Found previously
    RETURN false;
END IF;

IF depth > 300 THEN
    -- There is a real risk of hitting the recursion limit so we need to do multiple passes
    INSERT INTO c05_numbers_to_check(number)
    VALUES (number);

    RETURN false;
END IF;

FOR button_id IN SELECT c05_button.button_id FROM c05_button LOOP
    new_number = c05_push_button(number, button_id);

    INSERT INTO c05_found_number(parent_number, button_id, number)
    VALUES (number, button_id, new_number);

    PERFORM c05_press_all_buttons(new_number, depth + 1);

END LOOP;

RETURN false;
END;
$$;


DO $$
BEGIN
    DELETE FROM c05_button WHERE button_id = 1; -- Deleting the fake button from part 1

    INSERT INTO c05_numbers_to_check(number)
    VALUES (0);

    WHILE (SELECT COUNT(*) FROM c05_numbers_to_check) > 0 LOOP
        PERFORM c05_press_all_buttons(
                (SELECT number FROM c05_numbers_to_check LIMIT 1),
                1
        );
    END LOOP;
END;
$$;


COPY (
    SELECT SUM(DISTINCT(parent_number))
    FROM c05_found_number
)
TO '/2026/05/solution-2.txt';


-- CREATE TABLE c05_target_number (
--     number integer NOT NULL,
--     checked bool NOT NULL,
--     reachable bool
-- );


-- INSERT INTO c05_target_number
-- SELECT GENERATE_SERIES(0,5), false, NULL;
-- -- SELECT GENERATE_SERIES(0,9999), false, NULL;
--
--
-- DO $$
-- DECLARE next_number INTEGER;
-- DECLARE number_reachable bool;
-- BEGIN
--     WHILE (SELECT COUNT(*) FROM c05_target_number WHERE NOT checked) != 0 LOOP
--         next_number = (SELECT number FROM c05_target_number WHERE NOT checked ORDER BY number LIMIT 1);
--
--         number_reachable = c05_check_number_reachable(next_number);
--
--         UPDATE c05_target_number
--         SET checked = TRUE, reachable = number_reachable
--         WHERE number = next_number;
--
--     END LOOP;
-- END;
-- $$;


