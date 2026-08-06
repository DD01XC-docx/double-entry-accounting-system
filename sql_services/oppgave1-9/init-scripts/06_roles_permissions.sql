-- 4 ROLES: 
-- 1. regnskap_admin (fulle retigheter)
-- 2. revisor (SELECT on all tables)
-- 3. regnskapsforer (SELECT on all + INSERT/UPDATE transaksjoner, posteringer, mva-linjer ) !NO DELETE!
-- 4. les_tilgang (SELECT on Kontoer, Kontoklasser, Valutaer)
-- USERS:
-- 1. dba_ola (regnskap_admin)
-- 2. revisor_kari (revisor-rollen)
-- 3. bokforer_per (regnskapsforer)
-- 4. ekstern_revisor (les_tilgang)

-- DEL A: 
-- create roles:
CREATE ROLE regnskap_admin;
CREATE ROLE revisor;
CREATE ROLE regnskapsforer;
CREATE ROLE les_tilgang;

-- create users:
CREATE USER dba_ola WITH PASSWORD 'ola_123';
CREATE USER revisor_kari WITH PASSWORD 'kari_123';
CREATE USER bokforer_per WITH PASSWORD 'per_123';
CREATE USER ekstern_revisor WITH PASSWORD 'ekster_123';

-- DEL B:
-- grant privileges:

-- regnskap_admin (full tilgang til alle tabeller)
GRANT SELECT, INSERT, UPDATE, DELETE ON boker TO regnskap_admin;
GRANT SELECT, INSERT, UPDATE, DELETE ON valutaer TO regnskap_admin;
GRANT SELECT, INSERT, UPDATE, DELETE ON kontoklasser TO regnskap_admin;
GRANT SELECT, INSERT, UPDATE, DELETE ON kontoer TO regnskap_admin;
GRANT SELECT, INSERT, UPDATE, DELETE ON regnskapsperioder TO regnskap_admin;
GRANT SELECT, INSERT, UPDATE, DELETE ON transaksjoner TO regnskap_admin;
GRANT SELECT, INSERT, UPDATE, DELETE ON posteringer TO regnskap_admin;
GRANT SELECT, INSERT, UPDATE, DELETE ON valutakurser TO regnskap_admin;
GRANT SELECT, INSERT, UPDATE, DELETE ON mva_koder TO regnskap_admin;
GRANT SELECT, INSERT, UPDATE, DELETE ON mva_linjer TO regnskap_admin;

-- revisor ( only SELECT on all the tables):

GRANT SELECT ON boker TO revisor;
GRANT SELECT ON valutaer TO revisor;
GRANT SELECT ON kontoklasser TO revisor;
GRANT SELECT ON kontoer TO revisor;
GRANT SELECT ON regnskapsperioder TO revisor;
GRANT SELECT ON transaksjoner TO revisor;
GRANT SELECT ON posteringer TO revisor;
GRANT SELECT ON valutakurser TO revisor;
GRANT SELECT ON mva_koder TO revisor;
GRANT SELECT ON mva_linjer TO revisor;

-- regnskapsforer (SELECT on all, INSERT/UPDATE transaksjoner, posteringer, mva-linjer )

GRANT SELECT ON boker TO regnskapsforer;
GRANT SELECT ON valutaer TO regnskapsforer;
GRANT SELECT ON kontoklasser TO regnskapsforer;
GRANT SELECT ON kontoer TO regnskapsforer;
GRANT SELECT ON regnskapsperioder TO regnskapsforer;
GRANT SELECT, INSERT, UPDATE ON transaksjoner TO regnskapsforer;
GRANT SELECT, INSERT, UPDATE ON posteringer TO regnskapsforer;
GRANT SELECT ON valutakurser TO regnskapsforer;
GRANT SELECT ON mva_koder TO regnskapsforer;
GRANT SELECT, INSERT, UPDATE ON mva_linjer TO regnskapsforer;

--  les_tilgang (only SELECT only on kontoer, kontoklasser, and valutaer)

GRANT SELECT ON kontoer TO les_tilgang;
GRANT SELECT ON kontoklasser TO les_tilgang;
GRANT SELECT ON valutaer TO les_tilgang;

-- grant role to user

GRANT regnskap_admin TO dba_ola;
GRANT revisor TO revisor_kari;
GRANT regnskapsforer TO bokforer_per;
GRANT les_tilgang TO ekstern_revisor;


-- Del C:
-- checking permissions:
SELECT grantee, table_name, privilege_type
FROM information_schema.role_table_grants
WHERE grantee IN ('regnskap_admin', 'revisor', 'regnskapsforer', 'les_tilgang')
ORDER BY grantee, table_name;

-- test 1: bokforer_per tries DELETE transaction
SET ROLE bokforer_per;

DELETE FROM transaksjoner
WHERE guid = 'some_id';
RESET ROLE;

-- test 2: ekstern_revisor tries to read transaksjoner
SET ROLE ekstern_revisor;

SELECT * FROM transaksjoner;
RESET ROLE;

-- test 3: ekstern_revisor tries to read kontoer
SET ROLE ekstern_revisor;

SELECT * FROM kontoer;
RESET ROLE;

--Del D:
-- enable RLS:
ALTER TABLE transaksjoner ENABLE ROW LEVEL SECURITY;

-- POLICY for regnskapsforer:

CREATE POLICY policy_aar_filter
ON transaksjoner
FOR SELECT
TO regnskapsforer
USING (
    EXTRACT(YEAR FROM bilagsdato) = EXTRACT(YEAR FROM CURRENT_DATE)
); 



-- POLICY for revisor:

CREATE POLICY policy_revisor_alt
ON transaksjoner
FOR SELECT 
TO revisor
USING (true);











