
CREATE OR REPLACE FUNCTION c04_check_instruction(barcode varchar, instruction varchar)
  RETURNS bool
AS
$$
SELECT SUBSTRING(REPEAT(instruction, 8), 0, LENGTH(barcode) + 1) ~ replace(barcode, '?', '[roygbv]')
$$
LANGUAGE SQL;


CREATE OR REPLACE FUNCTION c04_unnest_barcode(barcode varchar)
  RETURNS table (characters varchar)
AS
$$
SELECT distinct unnest(string_to_array(
        COALESCE(NULLIF(replace(barcode, '?', ''), ''), 'r')
    , null))
$$
LANGUAGE SQL;


CREATE OR REPLACE FUNCTION c04_get_possible_instructions(barcode varchar)
  RETURNS table (instruction_option varchar)
AS
$$
WITH RECURSIVE options as (
	SELECT characters::TEXT AS option, 1 AS option_length
	FROM c04_unnest_barcode(barcode)
    UNION all
    select o.option || ub.characters, option_length + 1
  from options o
  cross join c04_unnest_barcode(barcode) ub
  WHERE option_length < LENGTH(barcode)
)
select option from options
$$
LANGUAGE SQL;


COPY (
    WITH minimum_instructions AS (
        with barcodes_with_options as (
            select b.barcode_id, b.barcode, gpi.instruction_option
            from c04_barcode b
            cross join c04_get_possible_instructions(b.barcode) gpi
            where c04_check_instruction(b.barcode, gpi.instruction_option)
        )
        select barcode_id, barcode, min(length(instruction_option)) as minimum_instruction
        from barcodes_with_options
        group by barcode_id, barcode
        order by barcode_id
    )
    SELECT sum(minimum_instruction) FROM minimum_instructions
)
TO '/2026/04/solution-1.txt';




-- loop
-- for each character
-- check if current built pattern works
-- if not, append the needed character
-- if yes, continue
-- Otherwise, append the needed character