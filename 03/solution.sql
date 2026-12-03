
CREATE OR REPLACE FUNCTION c03_point_distance(x_1 integer, y_1 integer, x_2 integer, y_2 integer)
  RETURNS numeric
AS
$$
SELECT round((|/((x_2 - x_1)^2 + (y_2 - y_1)^2))::numeric, 4)
$$
LANGUAGE SQL;


CREATE OR REPLACE FUNCTION c03_add_90_d_distance_x(distance double precision, angle double precision, x_value integer)
  RETURNS numeric
AS
$$
SELECT x_value - round(distance * cos(angle + (90 * (pi() / 180))))
$$
LANGUAGE SQL;


CREATE OR REPLACE FUNCTION c03_add_90_d_distance_y(distance double precision, angle double precision, y_value integer)
  RETURNS numeric
AS
$$
SELECT y_value - round(distance * sin(angle + (90 * (pi() / 180))))
$$
LANGUAGE SQL;


-- Squares
-- 1.2
-- ...
-- 3.4
COPY (
    WITH squares AS (
        select
            p1.x_value as x_1, p1.y_value as y_1,
            p2.x_value as x_2, p2.y_value as y_2,
            p3.x_value as x_3, p3.y_value as y_3,
            p4.x_value as x_4, p4.y_value as y_4
        from c03_point p1
        join c03_point p2 on p1.point_id < p2.point_id and p1.y_value = p2.y_value
        join c03_point p3 on p2.point_id < p3.point_id and p1.x_value = p3.x_value
            and ((p3.y_value - p1.y_value) = (p2.x_value - p1.x_value))
        join c03_point p4 on p3.point_id < p4.point_id and p2.x_value = p4.x_value and p3.y_value = p4.y_value
            and ((p4.y_value - p2.y_value) = (p2.x_value - p1.x_value))
    )
    SELECT COUNT(*) FROM squares
)
TO '/2026/03/solution-1.txt';

-- ....1..
-- .......
-- 4......
-- .......
-- ......2
-- .......
-- ..3....
COPY (
    WITH squares AS (
        with straight_lines as (
            select
                p1.point_id as p1_id,
                p2.point_id as p2_id,
                p1.x_value as p1_x,
                p1.y_value as p1_y,
                p2.x_value as p2_x,
                p2.y_value as p2_y,
                c03_point_distance(p1.x_value, p1.y_value, p2.x_value, p2.y_value) as p1_p2_distance,
                atan2(p1.y_value - p2.y_value, p1.x_value - p2.x_value) as p1_p2_angle
            from c03_point p1
            join c03_point p2 on p1.point_id != p2.point_id
        )
        select
            sl.*, p3.*, p4.*,
            array_sort(array[
                array[sl.p1_x, sl.p1_y],
                array[sl.p2_x, sl.p2_y],
                array[p3.x_value, p3.y_value],
                array[p4.x_value, p4.y_value]
                ]) as points
        from straight_lines sl
        join c03_point p3 on p3.point_id not in (sl.p1_id, sl.p2_id)
            and p3.x_value = c03_add_90_d_distance_x(sl.p1_p2_distance, sl.p1_p2_angle, sl.p2_x)
            and p3.y_value = c03_add_90_d_distance_y(sl.p1_p2_distance, sl.p1_p2_angle, sl.p2_y)
        join c03_point p4 on p4.point_id not in (sl.p1_id, sl.p2_id, p3.point_id)
            and p4.x_value = c03_add_90_d_distance_x(sl.p1_p2_distance, sl.p1_p2_angle, sl.p1_x)
            and p4.y_value = c03_add_90_d_distance_y(sl.p1_p2_distance, sl.p1_p2_angle, sl.p1_y)
    )
    SELECT COUNT(DISTINCT points) FROM squares
)
TO '/2026/03/solution-2.txt';