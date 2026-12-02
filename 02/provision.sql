
CREATE TABLE c02_raw_instruction (
    steps VARCHAR(1200) NOT NULL
);

CREATE TABLE c02_instruction (
    step_number SERIAL PRIMARY KEY,
    step_colour VARCHAR(1) NOT NULL
);

COPY c02_raw_instruction(steps)
FROM '/2026/02/input.txt';

INSERT INTO c02_instruction(step_colour)
SELECT unnest(string_to_array(steps, NULL)) from c02_raw_instruction;