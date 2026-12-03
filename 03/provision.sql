
CREATE TABLE c03_raw_rows (
    row_id SERIAL PRIMARY KEY,
    row_contents VARCHAR(1200) NOT NULL
);

CREATE TABLE c03_point (
    point_id SERIAL PRIMARY KEY,
    x_value integer NOT NULL,
    y_value integer NOT NULL
);

COPY c03_raw_rows(row_contents)
FROM '/2026/03/input.txt';

INSERT INTO c03_point(x_value, y_value)
WITH points AS (
    SELECT row_id - 1 AS y_value,
           UNNEST(string_to_array(row_contents, NULL)) AS point_type,
           generate_series(0, LENGTH(row_contents) - 1) AS x_value
    FROM c03_raw_rows
)
SELECT x_value, y_value
FROM points WHERE point_type = '#';

