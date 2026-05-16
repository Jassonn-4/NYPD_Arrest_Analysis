-- Clean table with appropriate data types and handling of '(null)' values
CREATE TABLE clean_arrest AS
SELECT 
	arrest_key,
	TO_DATE(arrest_date, 'MM/DD/YYYY') AS arrest_date,
	NULLIF(pd_cd, '(null)')::INT AS pd_cd,
	pd_desc,
	NULLIF(ky_cd, '(null)')::INT AS ky_cd,
	ofns_desc,
	law_code,
	law_cat_cd,
	arrest_boro,
	NULLIF(arrest_precinct, '(null)')::INT AS arrest_precinct,
	NULLIF(jurisdiction_code, '(null)')::INT AS jurisdiction_code,
	age_group,
	perp_sex,
	perp_race,
	NULLIF(x_coord_cd, '(null)')::INT AS x_coord_cd,
	NULLIF(y_coord_cd, '(null)')::INT AS y_coord_cd,
	NULLIF(latitude, '(null)')::FLOAT AS latitude,
	NULLIF(longitude, '(null)')::FLOAT AS longitude,
	location
FROM raw_arrest


SELECT * FROM clean_arrest
WHERE age_group is NUll;

-- updates null handling
UPDATE clean_arrest
SET 
    age_group = NULLIF(age_group, '(null)'),
    perp_sex  = NULLIF(perp_sex, '(null)');

-- look for duplicates
SELECT arrest_key, COUNT(*)
FROM clean_arrest
GROUP BY arrest_key
HAVING COUNT(*) > 1;

-- total arrests for year
SELECT COUNT(*) AS total_rows
FROM clean_arrest;

ALTER TABLE clean_arrest
ADD PRIMARY KEY(arrest_key);

-- validate latitude and longitude values
SELECT COUNT(*) AS invalid_lat
FROM clean_arrest
WHERE latitude IS NULL
   OR latitude NOT BETWEEN -90 AND 90;

SELECT COUNT(*) AS invalid_long
FROM clean_arrest
WHERE longitude IS NULL
   OR longitude NOT BETWEEN -180 AND 180;


--- views ----
CREATE VIEW vw_arrest_analysis AS 
SELECT
   arrest_date,
   arrest_boro,
   age_group,
   perp_sex,
   perp_race,
   pd_desc,
   latitude,
   longitude
FROM clean_arrest;

SELECT * FROM vw_arrest_analysis;

CREATE VIEW vw_arrest_by_month AS
SELECT
	DATE_TRUNC('month', arrest_date) AS month,
	COUNT(*) AS total_arrests
FROM clean_arrest
GROUP BY month
ORDER BY month;

SELECT * FROM vw_arrest_by_month;


CREATE VIEW vw_arrest_by_boro AS
SELECT
	arrest_boro,
	COUNT(*) AS total_arrests
FROM clean_arrest
GROUP BY arrest_boro;

SELECT * FROM vw_arrest_by_boro;

CREATE VIEW vw_arrest_map AS
SELECT
	latitude,
	longitude,
	arrest_boro,
	ofns_desc
FROM clean_arrest
WHERE latitude IS NOT NULL AND longitude IS NOT NULL;

SELECT * FROM vw_arrest_map;

SELECT 
    DATE_TRUNC('month', arrest_date) AS month,
    COUNT(*) AS total_arrests
FROM clean_arrest
GROUP BY month
ORDER BY month;

CREATE VIEW vw_arrest_overtime AS 
SELECT 
    DATE_TRUNC('month', arrest_date) AS month,
    COUNT(*) AS total_arrests
FROM clean_arrest
GROUP BY month
ORDER BY month;

SELECT * FROM vw_arrest_overtime;

SELECT 
    ofns_desc,
    COUNT(*) AS total_arrests
FROM clean_arrest
GROUP BY ofns_desc
ORDER BY total_arrests DESC;

CREATE VIEW vw_topArrest AS 
SELECT 
    ofns_desc,
    COUNT(*) AS total_arrests
FROM clean_arrest
GROUP BY ofns_desc
ORDER BY total_arrests DESC;

SELECT * FROM vw_topArrest;

CREATE VIEW vw_arrests_demographics AS
SELECT
    arrest_boro,
    age_group,
    perp_sex,
    perp_race,
    COUNT(*) AS total_arrests
FROM clean_arrest
GROUP BY 
    arrest_boro,
    age_group,
    perp_sex,
    perp_race;

SELECT * FROM vw_arrests_demographics;

-- exports --
COPY (SELECT * FROM vw_arrest_analysis)
TO '/Users/jasonrincon/Desktop/NYPD/arrest_analysis.csv'
WITH (FORMAT csv, HEADER true);

COPY (SELECT * FROM vw_arrest_by_boro)
TO '/Users/jasonrincon/Desktop/NYPD/arrest_by_boro.csv'
WITH (FORMAT csv, HEADER true);

COPY (SELECT * FROM vw_arrest_by_month)
TO '/Users/jasonrincon/Desktop/NYPD/arrest_by_month.csv'
WITH (FORMAT csv, HEADER true);

COPY (SELECT * FROM vw_arrest_map)
TO '/Users/jasonrincon/Desktop/NYPD/arrest_map.csv'
WITH (FORMAT csv, HEADER true);

COPY (SELECT * FROM vw_topArrest)
TO '/Users/jasonrincon/Desktop/NYPD/topArrest.csv'
WITH (FORMAT csv, HEADER true);

COPY (SELECT * FROM vw_arrests_demographics)
TO '/Users/jasonrincon/Desktop/NYPD/vw_arrests_demographics.csv'
WITH (FORMAT csv, HEADER true);
