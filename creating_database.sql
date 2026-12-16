CREATE TABLE IF NOT EXISTS suppliers (
 supplier_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 supplier_name VARCHAR(100) UNIQUE NOT NULL 
);
CREATE TABLE IF NOT EXISTS drugs (
 drug_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 generic_code INTEGER,
 generic_name TEXT,
 molecule TEXT,
 brand_name TEXT,
 supplier_id INTEGER REFERENCES suppliers(supplier_id),
 UNIQUE (generic_code, brand_name, supplier_id)
);
CREATE TABLE IF NOT EXISTS supply (
 supply_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 drug_id INTEGER REFErENCES drugs(drug_id),
 year SMALLINT,
 supply_type TEXT,
 is_temporary_license BOOLEAN,
 price NUMERIC,
 quantity BIGINT,
 total_value BIGINt
);
ALTEr TABLE supply add Column if not exists registrarion_date DATE;
CREATE TABLE IF NOT EXISTS staging (
    row_number TEXT,
    year TEXT,
    generic_code TEXT,
    generic_name TEXT,
    molecule TEXT,
    brand_name TEXT,
    supplier_name TEXT,
    registration_date TEXT,
    supply_type TEXT,
    is_temporary_license TEXT,
    price TEXT,
    quantity TEXT,
    total_value TEXT
);


INSERT INTO suppliers(supplier_name) SELECT distinct supplier_name from staging
ON CONFLICT (supplier_name) DO NOTHING;

select * from suppliers;

CREATE UNIQUE INDEX IF NOT EXISTS uq_drugs_product
ON drugs (generic_code, brand_name, supplier_id)
NULLS NOT DISTINCT;

INSERT INTO drugs (generic_code, generic_name, molecule,brand_name, supplier_id)
SELECT DISTINCT
    CAST(staging.generic_code AS INTEGER),
    staging.generic_name,
    staging.molecule,
    staging.brand_name,
    suppliers.supplier_id
FROM staging
JOIN suppliers
ON staging.supplier_name = suppliers.supplier_name
ON CONFLICT (generic_code, brand_name, supplier_id)
DO NOTHING;

ALTER TABLE supply
DROP COLUMN IF EXISTS source_row_number;

ALTER TABLE supply
ALTER COLUMN registrarion_date TYPE TEXT;

INSERT INTO supply (
    drug_id,
    year,
    registrarion_date,
    supply_type,
    is_temporary_license,
    price,
    quantity,
    total_value
)
SELECT
    drugs.drug_id,
    staging.year::SMALLINT,
    staging.registration_date,
    staging.supply_type,
    CASE
        WHEN staging.is_temporary_license = 'بله' THEN TRUE
        WHEN staging.is_temporary_license = 'خیر' THEN FALSE
        ELSE NULL
    END,
   	NULLIF(NULLIF(REPLACE(TRIM(staging.price), ',', ''), '-'), '')::NUMERIC,
	NULLIF(NULLIF(REPLACE(TRIM(staging.quantity), ',', ''), '-'), '')::BIGINT,
	NULLIF(NULLIF(REPLACE(TRIM(staging.total_value), ',', ''), '-'), '')::BIGINT
FROM staging
JOIN suppliers
ON staging.supplier_name = suppliers.supplier_name
JOIN drugs
ON staging.generic_code::INTEGER IS NOT DISTINCT FROM drugs.generic_code
AND staging.brand_name IS NOT DISTINCT FROM drugs.brand_name
AND suppliers.supplier_id = drugs.supplier_id
WHERE NOT EXISTS (SELECT 1 FROM supply);