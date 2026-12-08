
CREATE TABLE c04_barcode (
    barcode_id SERIAL PRIMARY KEY,
    barcode VARCHAR(1200) NOT NULL
);

COPY c04_barcode(barcode)
FROM '/2026/04/input.txt';
