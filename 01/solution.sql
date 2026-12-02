CREATE OR REPLACE FUNCTION integer_multiply(id_1 integer, id_2 integer)
  RETURNS integer
AS
$$
SELECT id_1 * id_2
$$
LANGUAGE SQL;


CREATE AGGREGATE multiply_rows(integer)
(
    sfunc = integer_multiply,
    stype = integer,
    initcond = 1
);


COPY (
    WITH top_3 AS (
        SELECT id, COUNT(*)
        FROM c01_container
        GROUP BY id
        ORDER BY COUNT DESC
        LIMIT 3
    )
    SELECT multiply_rows(id) FROM top_3
)
TO '/2026/01/solution-1.txt';


COPY (
    WITH top_3 AS (
        SELECT id, COUNT(*)
        FROM c01_container
        GROUP BY id
        ORDER BY COUNT ASC
        LIMIT 3
    )
    SELECT multiply_rows(id) FROM top_3
)
TO '/2026/01/solution-2.txt';