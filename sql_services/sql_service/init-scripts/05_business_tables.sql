-- =============================================================================
-- OPPGAVE 5 — Setup: Opprette forretnings-tabeller og testdata
-- Forutsetning: oppgave1.sql og oppgave2.sql fra Oppgave 1 og 2 er kjørt.
-- =============================================================================

CREATE EXTENSION IF NOT EXISTS pgcrypto;

-- Betalingsbetingelser
CREATE TABLE IF NOT EXISTS betalingsbetingelser (
    guid                      CHAR(32)      PRIMARY KEY,
    navn                      VARCHAR(100)  NOT NULL,
    dager_til_forfall         INTEGER       NOT NULL DEFAULT 30,
    rabatt_prosent            NUMERIC(5,2)  DEFAULT 0,
    rabatt_dager              INTEGER       DEFAULT 0
);

-- Kunder
CREATE TABLE IF NOT EXISTS kunder (
    guid                      CHAR(32)      PRIMARY KEY,
    bok_guid                  CHAR(32)      NOT NULL REFERENCES boker(guid),
    navn                      VARCHAR(200)  NOT NULL,
    organisasjonsnr           VARCHAR(20),
    epost                     VARCHAR(200),
    betalingsbetingelse_guid  CHAR(32)      REFERENCES betalingsbetingelser(guid)
);

-- Fakturaer
CREATE TABLE IF NOT EXISTS fakturaer (
    guid                      CHAR(32)      PRIMARY KEY,
    bok_guid                  CHAR(32)      NOT NULL REFERENCES boker(guid),
    fakturanummer             VARCHAR(30)   NOT NULL,
    type                      VARCHAR(10)   NOT NULL CHECK (type IN ('SALG','KJØP','UTGIFT')),
    status                    VARCHAR(15)   NOT NULL DEFAULT 'UTKAST'
                                               CHECK (status IN ('UTKAST','SENDT','BETALT','KREDITERT')),
    kunde_guid                CHAR(32)      REFERENCES kunder(guid),
    fakturadato               DATE          NOT NULL,
    forfallsdato              DATE          NOT NULL,
    valuta_guid               CHAR(32)      NOT NULL REFERENCES valutaer(guid),
    transaksjon_guid          CHAR(32)      REFERENCES transaksjoner(guid)
);

-- Fakturalinjer
CREATE TABLE IF NOT EXISTS fakturalinjer (
    guid                      CHAR(32)      PRIMARY KEY,
    faktura_guid              CHAR(32)      NOT NULL REFERENCES fakturaer(guid) ON DELETE CASCADE,
    beskrivelse               VARCHAR(500)  NOT NULL,
    antall                    NUMERIC(12,4) NOT NULL DEFAULT 1,
    enhetspris_teller         BIGINT        NOT NULL,
    enhetspris_nevner         INTEGER       NOT NULL DEFAULT 100 CHECK (enhetspris_nevner > 0),
    mva_kode_guid             CHAR(32)      REFERENCES mva_koder(guid),
    inntektskonto_guid        CHAR(32)      REFERENCES kontoer(guid)
);

DO $$
DECLARE 
    -- betalingsbetingelser
    betalingsbetingelse_guid CHAR(32) := REPLACE(gen_random_uuid()::text, '-', '');

    -- kunder
    kunder_guid_1 CHAR(32) := REPLACE(gen_random_uuid()::text, '-', '');
    kunder_guid_2 CHAR(32) := REPLACE(gen_random_uuid()::text, '-', '');

    -- fakturaer
    -- F-2026-001 (TechNord AS, scenario 3)
    faktura_guid_1 CHAR(32) := REPLACE(gen_random_uuid()::text, '-', '');
    -- F-2026-002 (Göteborg Tech AB, scenario 8)
    faktura_guid_2 CHAR(32) := REPLACE(gen_random_uuid()::text, '-', '');

    -- fakturalinjer
    fakturalinje_guid_1 CHAR(32) := REPLACE(gen_random_uuid()::text, '-', '');
    fakturalinje_guid_2 CHAR(32) := REPLACE(gen_random_uuid()::text, '-', '');

BEGIN

    -- =============================================================================
    -- Testdata for Oppgave 5
    -- =============================================================================

    -- Betalingsbetingelse: 30 dager netto
    INSERT INTO betalingsbetingelser (guid, navn, dager_til_forfall)
    VALUES (betalingsbetingelse_guid, '30 dager netto', 30);

    -- Kunder
    INSERT INTO kunder (guid, bok_guid, navn, organisasjonsnr, epost, betalingsbetingelse_guid)
    VALUES
        (kunder_guid_1,
         (SELECT guid FROM boker LIMIT 1),
         'TechNord AS', '123456789', 'regnskap@technord.no',
         (SELECT guid FROM betalingsbetingelser WHERE navn = '30 dager netto')),

        (kunder_guid_2,
         (SELECT guid FROM boker LIMIT 1),
         'Göteborg Tech AB', '556789012', 'invoice@goteborgtech.se',
         (SELECT guid FROM betalingsbetingelser WHERE navn = '30 dager netto'));

    -- Faktura F-2026-001 (TechNord AS, scenario 3)
    INSERT INTO fakturaer
        (guid, bok_guid, fakturanummer, type, status, kunde_guid, fakturadato, forfallsdato, valuta_guid, transaksjon_guid)
    VALUES
        (faktura_guid_1,
         (SELECT guid FROM boker LIMIT 1),
         'F-2026-001', 
         'SALG',
         'BETALT',
         (SELECT guid FROM kunder WHERE navn = 'TechNord AS'),
         '2026-01-20',
         '2026-02-20',
         (SELECT guid FROM valutaer WHERE kode = 'NOK'),
         (SELECT guid FROM transaksjoner WHERE bilagsnummer = '3'));

    -- Fakturalinje for F-2026-001: 50 timer konsulentbistand à 1 000 kr
    INSERT INTO fakturalinjer
        (guid, faktura_guid, beskrivelse, antall, enhetspris_teller, enhetspris_nevner, mva_kode_guid, inntektskonto_guid)
    VALUES
        (fakturalinje_guid_1,
         (SELECT guid FROM fakturaer WHERE fakturanummer = 'F-2026-001'),
         'Konsulentbistand januar 2026',
         50, 
         100000, 
         100,
         (SELECT guid FROM mva_koder WHERE kode = 'MVA25_UT'),
         (SELECT guid FROM kontoer WHERE kontonummer = 3100));

    -- Faktura F-2026-002 (Göteborg Tech AB, scenario 8)
    INSERT INTO fakturaer
        (guid, bok_guid, fakturanummer, type, status, kunde_guid, fakturadato, forfallsdato, valuta_guid, transaksjon_guid)
    VALUES
        (faktura_guid_2,
         (SELECT guid FROM boker LIMIT 1),
         'F-2026-002', 
         'SALG', 
         'BETALT',
         (SELECT guid FROM kunder WHERE navn = 'Göteborg Tech AB'),
         '2026-04-10',
         '2026-05-10',
         (SELECT guid FROM valutaer WHERE kode = 'SEK'),
         (SELECT guid FROM transaksjoner WHERE bilagsnummer = '8A'));

    -- Fakturalinje for F-2026-002: 100 timer à 500 SEK
    INSERT INTO fakturalinjer
        (guid, faktura_guid, beskrivelse, antall, enhetspris_teller, enhetspris_nevner, mva_kode_guid, inntektskonto_guid)
    VALUES
        (fakturalinje_guid_2,
         (SELECT guid FROM fakturaer WHERE fakturanummer = 'F-2026-002'),
         'Systemutvikling april 2026',
         100,
         50000,
         100,
         NULL,  -- Eksport: ingen norsk MVA
         (SELECT guid FROM kontoer WHERE kontonummer = 3100));

END $$;

-- DEL A: OPPRETT VIEW

DROP VIEW IF EXISTS v_salgsrapport CASCADE;
CREATE VIEW v_salgsrapport AS
SELECT 
    k.navn AS kundenavn, 
    f.fakturanummer, 
    f.fakturadato, 
    fl.beskrivelse AS varebeskrivelse, 
    fl.antall, 
    ROUND(fl.enhetspris_teller::numeric/fl.enhetspris_nevner, 2) AS enhetspris_eks_mva,
    ROUND(mk.sats_teller::numeric/mk.sats_nevner * 100, 2) AS mva_sats,
    ROUND(fl.antall * (fl.enhetspris_teller::numeric/fl.enhetspris_nevner) * (1 + mk.sats_teller::numeric/mk.sats_nevner), 2) AS total_belop_incl_mva
FROM fakturaer f JOIN fakturalinjer fl
    ON f.guid = fl.faktura_guid
            JOIN kunder k
    ON f.kunde_guid = k.guid
            LEFT JOIN mva_koder mk
    ON fl.mva_kode_guid = mk.guid
            LEFT JOIN kontoer ko
    ON fl.inntektskonto_guid = ko.guid; 


-- DEL B: EXPLAIN ANALYZE FOR VANLIG VIEW

EXPLAIN (ANALYZE, BUFFERS, FORMAT TEXT)
SELECT * FROM v_salgsrapport;

-- DEL C: OPPRETT MATERIALIZED VIEW

CREATE MATERIALIZED VIEW mv_salgsrapport AS
SELECT * FROM v_salgsrapport;

