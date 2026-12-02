
CREATE TABLE c02_processed_instruction (
    new_step_number SERIAL PRIMARY KEY,
    step_number integer NOT NULL,
    step_colour VARCHAR(1) NOT NULL,
    previous_step_colour VARCHAR(1),
    moved_distance integer
);

INSERT INTO c02_processed_instruction(step_number, step_colour, previous_step_colour, moved_distance)
WITH lagged_instructions AS (
    SELECT step_number, step_colour,
      LAG(step_colour, 1, 'r') OVER (
          ORDER by POSITION(step_colour IN 'rvbgyo') ASC
      ) as previous_step_colour
    FROM c02_instruction
    ORDER BY POSITION(step_colour IN 'rvbgyo') ASC
)
SELECT step_number, step_colour, previous_step_colour,
POSITION(step_colour IN SUBSTRING('roygbv' || 'roygbv', previous_step_colour || '([roygbv]*)'))
FROM lagged_instructions;


COPY (
    SELECT SUM(moved_distance) FROM c02_processed_instruction
)
TO '/2026/02/solution-2.txt';