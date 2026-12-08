

CREATE FUNCTION c04_flat_barcode()
  RETURNS VARCHAR
AS
$$
select string_agg(b.barcode, '' order by b.barcode_id) from c04_barcode b;
$$
LANGUAGE SQL;


CREATE FUNCTION c04_check_validity(instruction varchar, barcode varchar)
  RETURNS bool
  LANGUAGE plpgsql
AS
$$
declare	instruction_arr char[] := string_to_array(instruction, null);
declare	barcode_arr char[] := string_to_array(barcode, null);
declare	instruction_index integer;
BEGIN
if length(instruction) < 10 then
    return false;
    -- Pure laziness because the below algorithm fails when its all question marks
end if;

for barcode_index in 0..(LENGTH(barcode) - 1) loop
    instruction_index := barcode_index % LENGTH(instruction);
    if barcode_arr[barcode_index + 1] != instruction_arr[instruction_index + 1] then
        if barcode_arr[barcode_index + 1] != '?' and instruction_arr[instruction_index + 1] != '?' then
            return false;
        end if;
    end if;
end loop;
return true;
END;
$$;


CREATE TABLE c04_instruction_candidate (
    instruction VARCHAR(25000) NOT NULL,
    valid bool
);


do $$
declare	barcode varchar := c04_flat_barcode();
begin
	for i in 1..LENGTH(barcode) loop
	    insert into c04_instruction_candidate(instruction, valid)
	    values (
	            SUBSTRING(barcode, 0, i + 1),
	            false
        );
	end loop;
end;
$$;


CREATE FUNCTION c04_check_instruction_at_length(instruction_length integer)
  RETURNS VARCHAR
AS
$$
SELECT c04_check_validity(instruction, c04_flat_barcode())
FROM c04_instruction_candidate
WHERE LENGTH(instruction) = instruction_length
ORDER BY LENGTH(instruction)
$$
LANGUAGE SQL;


do $$
declare	barcode varchar := c04_flat_barcode();
begin
	for i in 1..LENGTH(barcode) loop
	    if c04_check_instruction_at_length(i) then
            update c04_instruction_candidate set valid = true where length(instruction) = i;
        exit;
        end if;
	end loop;
end;
$$;


COPY (
    SELECT LENGTH(instruction)
    FROM c04_instruction_candidate
    WHERE valid
)
TO '/2026/04/solution-2.txt';
