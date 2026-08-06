-- Del A 

WITH RECURSIVE hierarkisk_kontoplan AS (
    
    SELECT 
        0 AS nivaa, 
        guid, 
        overordnet_guid, 
        kontonummer, 
        navn,
        navn::TEXT AS sti
    FROM kontoer
    WHERE overordnet_guid IS NULL

    UNION ALL 

    SELECT 
        hk.nivaa + 1, 
        k.guid, 
        k.overordnet_guid, 
        k.kontonummer, 
        k.navn,
        hk.sti || '  >  ' || k.navn
    FROM kontoer k
        JOIN hierarkisk_kontoplan hk
            ON k.overordnet_guid = hk.guid
)

SELECT 
    nivaa, 
    REPEAT ('  ', nivaa ) || COALESCE('  ' || kontonummer::TEXT, ' - ') AS kontnr, 
    REPEAT('    ', nivaa) || navn AS navn, 
    sti
FROM hierarkisk_kontoplan
ORDER BY sti;

-- Del B

WITH RECURSIVE 

konto_saldo AS (
    -- CTE 1 -> BASE DATA:
    SELECT 
        k.guid,
        k.overordnet_guid,
        k.kontonummer,
        k.navn,
        k.kontoklasse,
        COALESCE(SUM(p.belop_teller::numeric/p.belop_nevner), 0) AS egen_saldo
    FROM kontoer k 
    LEFT JOIN posteringer p 
         ON k.guid = p.konto_guid
    GROUP BY k.guid,
             k.overordnet_guid,
             k.kontonummer,
             k.navn,
             k.kontoklasse
),

-- CTE 2 -> HIERARCHY (RECURSIVE DATA)
hierarkisk_kontoplan (nivaa, guid, overordnet_guid, kontonummer, navn, kontoklasse, egen_saldo, sti ) 
AS (
    -- ANCHOR MEMBER
    -- find the root (top of the hierarchy)
    SELECT 0,
        ks.guid, 
        ks.overordnet_guid,
        ks.kontonummer,
        ks.navn,
        ks.kontoklasse,
        ks.egen_saldo,
        ks.navn::TEXT  -- casting the name so we could concantinate it later with name of child classes
    FROM konto_saldo ks
    WHERE ks.overordnet_guid IS NULL -- ROOT CONTO, LEVEL O 

    UNION ALL

    -- RECURSIVE MEMBER
    -- add child kontoer level by level
    SELECT
        hk.nivaa + 1,
        ks.guid, 
        ks.overordnet_guid,
        ks.kontonummer,
        ks.navn,
        ks.kontoklasse,
        ks.egen_saldo,
        hk.sti || ' > ' || ks.navn
    FROM konto_saldo ks 
    JOIN hierarkisk_kontoplan hk 
       ON ks.overordnet_guid = hk.guid
),


konto_tre AS (
    SELECT 
       guid AS forelder_guid,
       guid AS barn_guid
    FROM konto_saldo

UNION ALL

SELECT
    kt.forelder_guid,
    k.guid AS barn_guid
FROM kontoer k JOIN konto_tre kt
    ON k.overordnet_guid = kt.barn_guid
),

aggregert_saldo AS (
    SELECT
        kt.forelder_guid AS guid,
        ROUND(SUM(ks.egen_saldo),2) AS total_saldo
    FROM konto_tre kt
    JOIN konto_saldo ks 
        ON kt.barn_guid = ks.guid
    GROUP BY kt.forelder_guid
)

SELECT 
    hk.nivaa,
    hk.kontonummer,
    hk.navn,
    a.total_saldo
FROM hierarkisk_kontoplan hk
JOIN aggregert_saldo a 
    ON hk.guid = a.guid
WHERE hk.kontoklasse IN (1,2)
ORDER BY hk.kontonummer;