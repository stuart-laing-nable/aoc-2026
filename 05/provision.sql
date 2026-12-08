
CREATE TABLE c05_raw_input (
    input_string VARCHAR(200) NOT NULL
);


CREATE TABLE c05_button (
    button_id SERIAL PRIMARY KEY,
    button_string VARCHAR(20) NOT NULL,
    action VARCHAR(5) NOT NULL,
    value_1 char,
    value_2 char
);


COPY c05_raw_input(input_string)
FROM '/2026/05/input.txt';


-- Kind of a hack to make sure the permutations include not hitting a button
INSERT INTO c05_button(button_string, action, value_1, value_2)
SELECT '', '', '', '';


INSERT INTO c05_button(button_string, action, value_1, value_2)
WITH buttons AS (
    SELECT UNNEST(STRING_TO_ARRAY(input_string, ' ')) AS button_string
    FROM c05_raw_input
)
SELECT b.button_string,
    CASE
        WHEN b.button_string ~ 'oct' THEN 'OCT'
        WHEN b.button_string ~ 'bksp' THEN 'BKSP'
        WHEN b.button_string ~ '\*' THEN 'MUL'
        WHEN b.button_string ~ '/' THEN 'DIV'
        WHEN b.button_string ~ '->' THEN 'TRANS'
        ELSE 'APP'
    END AS action,
    SUBSTRING(button_string from '(\d)') AS value_1,
    SUBSTRING(button_string from '(\d)\]$') AS value_2
FROM buttons b;
