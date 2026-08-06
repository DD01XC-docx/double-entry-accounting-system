CREATE EXTENSION IF NOT EXISTS pgcrypto;

DO $$
DECLARE

    
    root_id CHAR(32) := REPLACE(gen_random_uuid()::text, '-', ''); --for parent-konto
    k1_id CHAR(32) := REPLACE(gen_random_uuid()::text, '-', '');
    k2_id CHAR(32) := REPLACE(gen_random_uuid()::text, '-', '');
    k3_id CHAR(32) := REPLACE(gen_random_uuid()::text, '-', '');
    k4_id CHAR(32) := REPLACE(gen_random_uuid()::text, '-', '');
    k5_id CHAR(32) := REPLACE(gen_random_uuid()::text, '-', '');
    k6_id CHAR(32) := REPLACE(gen_random_uuid()::text, '-', '');
    k7_id CHAR(32) := REPLACE(gen_random_uuid()::text, '-', '');
    k8_id CHAR(32) := REPLACE(gen_random_uuid()::text, '-', '');

    --valutaer
    nok_id CHAR(32) := REPLACE(gen_random_uuid()::text, '-', '');
    usd_id CHAR(32) := REPLACE(gen_random_uuid()::text, '-', '');
    sek_id CHAR(32) := REPLACE(gen_random_uuid()::text, '-', '');

    -- valutakurser:
    -- for scenario 6
    kurs_usd_1 CHAR(32) := REPLACE(gen_random_uuid()::text, '-', '');
    -- for scenario 8 del A
    kurs_sek_1 CHAR(32) := REPLACE(gen_random_uuid()::text, '-', '');
    -- for scenario 8 del B
    kurs_sek_2 CHAR(32) := REPLACE(gen_random_uuid()::text, '-', '');

    --bok som skal bruke det
    val_bok_id CHAR(32) := REPLACE(gen_random_uuid()::text, '-', '');

    --konto-numb-accounter
    v1920_acc_id CHAR(32) := REPLACE(gen_random_uuid()::text, '-', '');
    v2000_acc_id CHAR(32) := REPLACE(gen_random_uuid()::text, '-', '');
    v6560_acc_id CHAR(32) := REPLACE(gen_random_uuid()::text, '-', '');
    v2710_acc_id CHAR(32) := REPLACE(gen_random_uuid()::text, '-', '');
    v2400_acc_id CHAR(32) := REPLACE(gen_random_uuid()::text, '-', '');
    v1500_acc_id CHAR(32) := REPLACE(gen_random_uuid()::text, '-', '');
    v3100_acc_id CHAR(32) := REPLACE(gen_random_uuid()::text, '-', '');
    v2700_acc_id CHAR(32) := REPLACE(gen_random_uuid()::text, '-', '');
    v5000_acc_id CHAR(32) := REPLACE(gen_random_uuid()::text, '-', '');
    v2600_acc_id CHAR(32) := REPLACE(gen_random_uuid()::text, '-', '');
    v2780_acc_id CHAR(32) := REPLACE(gen_random_uuid()::text, '-', '');
    v5400_acc_id CHAR(32) := REPLACE(gen_random_uuid()::text, '-', '');
    v1350_acc_id CHAR(32) := REPLACE(gen_random_uuid()::text, '-', '');
    v2740_acc_id CHAR(32) := REPLACE(gen_random_uuid()::text, '-', '');
    v8160_acc_id CHAR(32) := REPLACE(gen_random_uuid()::text, '-', '');

    --mva
    mva_ut_id CHAR(32) := REPLACE(gen_random_uuid()::text, '-', '');
    mva_inn_id CHAR(32) := REPLACE(gen_random_uuid()::text, '-', '');

    -- mva_linjer
    mva_linjer_1_id CHAR(32) := REPLACE(gen_random_uuid()::text, '-', '');
    mva_linjer_2_id CHAR(32) := REPLACE(gen_random_uuid()::text, '-', '');

    --perdioder
    jan_per CHAR(32) := REPLACE(gen_random_uuid()::text, '-', '');
    feb_per CHAR(32) := REPLACE(gen_random_uuid()::text, '-', '');
    mar_per CHAR(32) := REPLACE(gen_random_uuid()::text, '-', '');
    apr_per CHAR(32) := REPLACE(gen_random_uuid()::text, '-', '');
    mai_per CHAR(32) := REPLACE(gen_random_uuid()::text, '-', '');
    jun_per CHAR(32) := REPLACE(gen_random_uuid()::text, '-', '');
    jul_per CHAR(32) := REPLACE(gen_random_uuid()::text, '-', '');
    aug_per CHAR(32) := REPLACE(gen_random_uuid()::text, '-', '');
    sep_per CHAR(32) := REPLACE(gen_random_uuid()::text, '-', '');
    okt_per CHAR(32) := REPLACE(gen_random_uuid()::text, '-', '');
    nov_per CHAR(32) := REPLACE(gen_random_uuid()::text, '-', '');
    des_per CHAR(32) := REPLACE(gen_random_uuid()::text, '-', '');

    --transaksjoner
    tran1_id CHAR(32) := REPLACE(gen_random_uuid()::text, '-', '');
    tran2_id CHAR(32) := REPLACE(gen_random_uuid()::text, '-', '');
    tran3_id CHAR(32) := REPLACE(gen_random_uuid()::text, '-', '');
    tran4_id CHAR(32) := REPLACE(gen_random_uuid()::text, '-', '');
    tran5_id CHAR(32) := REPLACE(gen_random_uuid()::text, '-', '');
    tran6_id CHAR(32) := REPLACE(gen_random_uuid()::text, '-', '');
    tran7_id CHAR(32) := REPLACE(gen_random_uuid()::text, '-', '');
    tran8_1id CHAR(32) := REPLACE(gen_random_uuid()::text, '-', '');
    tran8_2id CHAR(32) := REPLACE(gen_random_uuid()::text, '-', '');

    --posteringer
    pos1_1id CHAR(32) := REPLACE(gen_random_uuid()::text, '-', '');
    pos1_2id CHAR(32) := REPLACE(gen_random_uuid()::text, '-', '');
    pos2_1id CHAR(32) := REPLACE(gen_random_uuid()::text, '-', '');
    pos2_2id CHAR(32) := REPLACE(gen_random_uuid()::text, '-', '');
    pos2_3id CHAR(32) := REPLACE(gen_random_uuid()::text, '-', '');
    pos3_1id CHAR(32) := REPLACE(gen_random_uuid()::text, '-', '');
    pos3_2id CHAR(32) := REPLACE(gen_random_uuid()::text, '-', '');
    pos3_3id CHAR(32) := REPLACE(gen_random_uuid()::text, '-', '');
    pos4_1id CHAR(32) := REPLACE(gen_random_uuid()::text, '-', '');
    pos4_2id CHAR(32) := REPLACE(gen_random_uuid()::text, '-', '');
    pos5_1id CHAR(32) := REPLACE(gen_random_uuid()::text, '-', '');
    pos5_2id CHAR(32) := REPLACE(gen_random_uuid()::text, '-', '');
    pos5_3id CHAR(32) := REPLACE(gen_random_uuid()::text, '-', '');
    pos5_4id CHAR(32) := REPLACE(gen_random_uuid()::text, '-', '');
    pos5_5id CHAR(32) := REPLACE(gen_random_uuid()::text, '-', '');
    pos6_1id CHAR(32) := REPLACE(gen_random_uuid()::text, '-', '');
    pos6_2id CHAR(32) := REPLACE(gen_random_uuid()::text, '-', '');
    pos7_1id CHAR(32) := REPLACE(gen_random_uuid()::text, '-', '');
    pos7_2id CHAR(32) := REPLACE(gen_random_uuid()::text, '-', '');
    pos7_3id CHAR(32) := REPLACE(gen_random_uuid()::text, '-', '');
    pos7_4id CHAR(32) := REPLACE(gen_random_uuid()::text, '-', '');
    pos8_1id CHAR(32) := REPLACE(gen_random_uuid()::text, '-', '');
    pos8_2id CHAR(32) := REPLACE(gen_random_uuid()::text, '-', '');
    pos8_3id CHAR(32) := REPLACE(gen_random_uuid()::text, '-', '');
    pos8_4id CHAR(32) := REPLACE(gen_random_uuid()::text, '-', '');
    pos8_5id CHAR(32) := REPLACE(gen_random_uuid()::text, '-', '');

BEGIN

    INSERT INTO valutaer (guid, kode, navn, desimaler, hent_kurs_flag, kurs_kilde)
    VALUES
        (nok_id, 'NOK', 'Norske kroner', 2, FALSE, 'Norges Bank API'),
        (usd_id, 'USD', 'Amerikanske dollar', 2, TRUE, 'Norges Bank API'),
        (sek_id, 'SEK', 'Svenske kroner', 2, TRUE, 'Norges Bank API');

    -- valutakurser:
    INSERT INTO valutakurser (guid, fra_valuta_guid, til_valuta_guid, dato, kilde, type, kurs_teller, kurs_nevner)
    VALUES
        (kurs_usd_1, usd_id, nok_id, '2026-04-10', 'Norges Bank API', 'last', 1050, 100),
        (kurs_sek_1, sek_id, nok_id, '2026-04-10', 'Norges Bank API', 'last', 102, 100),
        (kurs_sek_2, sek_id, nok_id, '2026-05-10', 'Norges Bank API', 'last', 98, 100);

    INSERT INTO kontoklasser (klasse_nr, navn, type, normal_saldo, beskrivelse)
    VALUES 
        (1, 'Eiendeler', 'BALANSE', 'DEBET', 'Eiendelkontoer'),
        (2, 'Egenkapital og Gjeld', 'BALANSE', 'KREDIT', 'Egenkapital og gjeld'),
        (3, 'Salgsinntekter', 'RESULTAT', 'KREDIT', 'Driftsinntekter'),
        (4, 'Varekostnader', 'RESULTAT', 'DEBET', 'Varekostnader'),
        (5, 'Lønnkostnad', 'RESULTAT', 'DEBET', 'Lønn og personalkostnader'),
        (6, 'Driftskostnader', 'RESULTAT', 'DEBET', 'Direkte driftsrelaterte utgifter'),
        (7, 'Andre Driftskostnader', 'RESULTAT', 'DEBET', 'Administrative kostnader og Markedsføring kostnader'),
        (8, 'Finansposter', 'RESULTAT', 'DEBET', 'Finansinntekter og finanskostnader');

    INSERT INTO boker (guid, navn, organisasjonsnr, adresse, rot_konto_guid, regnskapsaar)
    VALUES
        (val_bok_id, 'DATA1500 Konsult AS', '28387823', 'Pilistredet 35', NULL, '2026-01-01');

    -- parent-konto 
    -- rootkontoen er tildelt kontoklasse 1 for å oppfylle kravet om NOT NULL og CHECK (1–8) i databasen. Dette er en teknisk løsning, siden rootkontoen ikke representerer en reell kontoklasse i regnskapet
    INSERT INTO kontoer (guid, bok_guid, overordnet_guid, valuta_guid, kontonummer, kontoklasse, gnucash_type, navn, beskrivelse, er_placeholder, er_skjult, mva_pliktig, mva_kode_guid)
    VALUES
        (root_id, val_bok_id, NULL, nok_id, NULL, 1, 'ROOT', 'Root Account', 'Top-level konto for hele kontoplanen', TRUE, FALSE, FALSE, NULL);

    -- update parent-konto for boker-table
    UPDATE boker SET rot_konto_guid = root_id WHERE guid = val_bok_id;

    -- child-kontoer 
    -- oppretter kontoer for hver kontoklasse (1–8) som plassholdere i kontoplanen
    -- kontoklasser representerer kun regler/klassifisering, derfor modelleres de også som kontoer for å kunne inngå i den hierarkiske strukturen

    INSERT INTO kontoer(guid, bok_guid, overordnet_guid, valuta_guid, kontonummer, kontoklasse, gnucash_type, navn, beskrivelse, er_placeholder, er_skjult, mva_pliktig, mva_kode_guid)
    VALUES
        (k1_id, val_bok_id, root_id, nok_id, NULL, 1, NULL, 'Eiendeler', NULL, TRUE, FALSE, FALSE, NULL),
        (k2_id, val_bok_id, root_id, nok_id, NULL, 2, NULL, 'Egenkapital og Gjeld', NULL, TRUE, FALSE, FALSE, NULL),
        (k3_id, val_bok_id, root_id, nok_id, NULL, 3, NULL, 'Salgsinntekter', NULL, TRUE, FALSE, FALSE, NULL),
        (k4_id, val_bok_id, root_id, nok_id, NULL, 4, NULL, 'Varekostnader', NULL, TRUE, FALSE, FALSE, NULL),
        (k5_id, val_bok_id, root_id, nok_id, NULL, 5, NULL, 'Lønnkostnad', NULL, TRUE, FALSE, FALSE, NULL),
        (k6_id, val_bok_id, root_id, nok_id, NULL, 6, NULL, 'Driftskostnader', NULL, TRUE, FALSE, FALSE, NULL),
        (k7_id, val_bok_id, root_id, nok_id, NULL, 7, NULL, 'Andre driftskostnader', NULL, TRUE, FALSE, FALSE, NULL),
        (k8_id, val_bok_id, root_id, nok_id, NULL, 8, NULL, 'Finansposter', NULL, TRUE, FALSE, FALSE, NULL);

    -- oppretter faktiske kontoer i kontoplanen som brukes til bokføring av transaksjoner
   INSERT INTO kontoer ( guid, bok_guid, overordnet_guid, valuta_guid, kontonummer, kontoklasse, gnucash_type, navn, beskrivelse, er_placeholder, er_skjult, mva_pliktig, mva_kode_guid)
   VALUES
        (v1920_acc_id, val_bok_id, k1_id, nok_id, 1920, 1, 'BANK', 'Bankinnskudd', NULL, FALSE, FALSE, FALSE, NULL),
        (v2000_acc_id, val_bok_id, k2_id, nok_id, 2000, 2, 'EQUITY', 'Aksjekapital', NULL, FALSE, FALSE, FALSE, NULL),
        (v6560_acc_id, val_bok_id, k6_id, nok_id, 6560, 6, 'EXPENSE', 'Rekvisita', NULL, FALSE, FALSE, TRUE, NULL),
        (v2710_acc_id, val_bok_id, k2_id, nok_id, 2710, 2, 'LIABILITY', 'Inngående MVA, høy sats', NULL, FALSE, FALSE, FALSE, NULL),
        (v2400_acc_id, val_bok_id, k2_id, nok_id, 2400, 2, 'LIABILITY', 'Leverandørgjeld', NULL, FALSE, FALSE, FALSE, NULL),
        (v1500_acc_id, val_bok_id, k1_id, nok_id, 1500, 1, 'ASSET', 'Kundefordringer', NULL, FALSE, FALSE, FALSE, NULL),
        (v3100_acc_id, val_bok_id, k3_id, nok_id, 3100, 3, 'INCOME', 'Salgsinntekt', NULL, FALSE, FALSE, TRUE, NULL),
        (v2700_acc_id, val_bok_id, k2_id, nok_id, 2700, 2, 'LIABILITY', 'Utgående MVA, høy sats', NULL, FALSE, FALSE, FALSE, NULL),
        (v5000_acc_id, val_bok_id, k5_id, nok_id, 5000, 5, 'EXPENSE', 'Lønn til ansatte', NULL, FALSE, FALSE, FALSE, NULL),
        (v2600_acc_id, val_bok_id, k2_id, nok_id, 2600, 2, 'LIABILITY', 'Forskuddstrekk', NULL, FALSE, FALSE, FALSE, NULL),
        (v2780_acc_id, val_bok_id, k2_id, nok_id, 2780, 2, 'LIABILITY', 'Skyldig arbeidsgiveravgift', NULL, FALSE, FALSE, FALSE, NULL),
        (v5400_acc_id, val_bok_id, k5_id, nok_id, 5400, 5, 'EXPENSE', 'Arbeidsgiveravgift', NULL, FALSE, FALSE, FALSE, NULL),
        (v1350_acc_id, val_bok_id, k1_id, usd_id, 1350, 1, 'ASSET', 'Aksjer i utenlandske selskaper', NULL, FALSE, FALSE, FALSE, NULL),
        (v2740_acc_id, val_bok_id, k2_id, nok_id, 2740, 2, 'LIABILITY', 'Oppgjørskonto MVA', NULL, FALSE, FALSE, FALSE, NULL),
        (v8160_acc_id, val_bok_id, k8_id, nok_id, 8160, 8, 'EXPENSE', 'Finansposter', NULL, FALSE, FALSE, FALSE, NULL);

    -- Note: Konto 2740 er definert i systemet,
    -- men brukes ikke i scenario 7 i henhold til oppgaveteksten
    

    --mvaKoder 2700 2710
    INSERT INTO mva_koder (guid, kode, navn, type, sats_teller, sats_nevner, mva_konto_guid, aktiv)
    VALUES
        (mva_ut_id, 'MVA25_UT', 'utgående 25%', 'UTGAAENDE', 25, 100, v2700_acc_id, TRUE),
        (mva_inn_id, 'MVA25_INN', 'inngående 25%', 'INNGAAENDE', 25, 100, v2710_acc_id, TRUE);

    UPDATE kontoer
    SET mva_kode_guid = mva_inn_id
    WHERE guid = v6560_acc_id;

    UPDATE kontoer
    SET mva_kode_guid = mva_ut_id
    WHERE guid = v3100_acc_id; 

    --perioder
    INSERT INTO regnskapsperioder(guid, bok_guid, navn, fra_dato, til_dato, status)
    VALUES
        (jan_per, val_bok_id, 'Januar 2026', '2026-01-01', '2026-01-31', 'AAPEN'),
        (feb_per, val_bok_id, 'Februar 2026', '2026-02-01', '2026-02-28', 'AAPEN'),
        (mar_per, val_bok_id, 'Mars 2026', '2026-03-01', '2026-03-31', 'AAPEN'),
        (apr_per, val_bok_id, 'April 2026', '2026-04-01', '2026-04-30', 'AAPEN'),
        (mai_per, val_bok_id, 'Mai 2026', '2026-05-01', '2026-05-31', 'AAPEN'),
        (jun_per, val_bok_id, 'Juni 2026', '2026-06-01', '2026-06-30', 'AAPEN'),
        (jul_per, val_bok_id, 'Juli 2026', '2026-07-01', '2026-07-31', 'AAPEN'),
        (aug_per, val_bok_id, 'August 2026', '2026-08-01', '2026-08-31', 'AAPEN'),
        (sep_per, val_bok_id, 'September 2026', '2026-09-01', '2026-09-30', 'AAPEN'),
        (okt_per, val_bok_id, 'Oktober 2026', '2026-10-01', '2026-10-31', 'AAPEN'),
        (nov_per, val_bok_id, 'November 2026', '2026-11-01', '2026-11-30', 'AAPEN'),
        (des_per, val_bok_id, 'Desember 2026', '2026-12-01', '2026-12-31', 'AAPEN');

    --transaksjoner
    --scenario1
    INSERT INTO transaksjoner(guid, bok_guid, valuta_guid, bilagsnummer, bilagsdato, posteringsdato, registreringsdato, beskrivelse, kilde, periode_guid)
    VALUES
        (tran1_id, val_bok_id, nok_id, '1', '2026-01-01', '2026-01-01', CURRENT_TIMESTAMP, 'Eieren skyter inn 200 000 kr i aksjekapital ved stiftelse av DATA1500 Konsult AS.', 'manuell', jan_per);

    INSERT INTO posteringer(guid, transaksjon_guid, konto_guid, tekst, handling, avstemmingsstatus, avstemmingsdato, belop_teller, belop_nevner, antall_teller, antall_nevner)
    VALUES
        (pos1_1id, tran1_id, v1920_acc_id, 'Innskudd aksjekapital', 'innskudd', 'y', '2026-01-01', 20000000, 100, 0, 1),
        (pos1_2id, tran1_id, v2000_acc_id, 'Innskudd aksjekapital', 'innskudd', 'y', '2026-01-01', -20000000, 100, 0, 1);

    --scenario2
    INSERT INTO transaksjoner(guid, bok_guid, valuta_guid, bilagsnummer, bilagsdato, posteringsdato, registreringsdato, beskrivelse, kilde, periode_guid)
    VALUES
        (tran2_id, val_bok_id, nok_id, '2', '2026-01-10', '2026-01-10', CURRENT_TIMESTAMP, 'DATA1500 Konsult AS kjøper kontorrekvisita for 4 375 kr inkl. 25% MVA', 'manuell', jan_per);

    INSERT INTO posteringer(guid, transaksjon_guid, konto_guid, tekst, handling, avstemmingsstatus, avstemmingsdato, belop_teller, belop_nevner, antall_teller, antall_nevner)
    VALUES
        (pos2_1id, tran2_id, v6560_acc_id, 'Rekvisita', 'kjop', 'n', NULL, 350000, 100, 0, 1),
        (pos2_2id, tran2_id, v2710_acc_id, 'Inngående MVA', 'kjop', 'n', NULL, 87500, 100, 0, 1),
        (pos2_3id, tran2_id, v2400_acc_id, 'Leverandørgjeld', 'kjop', 'n', NULL, -437500, 100, 0, 1);

    INSERT INTO mva_linjer (
        guid,
        transaksjon_guid,
        mva_kode_guid,
        grunnlag_teller,
        grunnlag_nevner,
        mva_belop_teller,
        mva_belop_nevner
    )
    VALUES
        (mva_linjer_1_id, tran2_id, mva_inn_id, 350000, 100, 87500, 100);

    --scenario3
    INSERT INTO transaksjoner(guid, bok_guid, valuta_guid, bilagsnummer, bilagsdato, posteringsdato, registreringsdato, beskrivelse, kilde, periode_guid)
    VALUES
        (tran3_id, val_bok_id, nok_id, '3', '2026-01-20', '2026-01-20', CURRENT_TIMESTAMP, 'Fakturering av en kunde (med utgående MVA)', 'manuell', jan_per);

    INSERT INTO posteringer(guid, transaksjon_guid, konto_guid, tekst, handling, avstemmingsstatus, avstemmingsdato, belop_teller, belop_nevner, antall_teller, antall_nevner)
    VALUES
        (pos3_1id, tran3_id, v1500_acc_id, 'Kundefordringer', 'salg', 'n', NULL, 6250000, 100, 0, 1),
        (pos3_2id, tran3_id, v3100_acc_id, 'Salgsinntekt, tjenester', 'salg', 'n', NULL, -5000000, 100, 0, 1),
        (pos3_3id, tran3_id, v2700_acc_id, 'Utgående MVA', 'salg', 'n', NULL, -1250000, 100, 0, 1);

    INSERT INTO mva_linjer (
        guid,
        transaksjon_guid,
        mva_kode_guid,
        grunnlag_teller,
        grunnlag_nevner,
        mva_belop_teller,
        mva_belop_nevner
    )
    VALUES
        (mva_linjer_2_id, tran3_id, mva_ut_id, 5000000, 100, 1250000, 100);

    --scenario4
    INSERT INTO transaksjoner(guid, bok_guid, valuta_guid, bilagsnummer, bilagsdato, posteringsdato, registreringsdato, beskrivelse, kilde, periode_guid)
    VALUES
        (tran4_id, val_bok_id, nok_id, '4', '2026-02-20', '2026-02-20', CURRENT_TIMESTAMP, 'TechNord AS betaler fakturaen fra Scenario 3 ved forfall.', 'manuell', feb_per);

    INSERT INTO posteringer(guid, transaksjon_guid, konto_guid, tekst, handling, avstemmingsstatus, avstemmingsdato, belop_teller, belop_nevner, antall_teller, antall_nevner)
    VALUES
        (pos4_1id, tran4_id, v1920_acc_id, 'Bankinnskudd', 'kundeinnbetaling', 'y', '2026-02-20', 6250000, 100, 0, 1),
        (pos4_2id, tran4_id, v1500_acc_id, 'Kundefordringer', 'kundeinnbetaling', 'y', '2026-02-20', -6250000, 100, 0, 1);

    --scenario5
    INSERT INTO transaksjoner(guid, bok_guid, valuta_guid, bilagsnummer, bilagsdato, posteringsdato, registreringsdato, beskrivelse, kilde, periode_guid)
    VALUES
        (tran5_id, val_bok_id, nok_id, '5', '2026-04-10', '2026-04-10', CURRENT_TIMESTAMP, 'Bedriften utbetaler lønn for mars 2026.', 'import', apr_per);

    INSERT INTO posteringer(guid, transaksjon_guid, konto_guid, tekst, handling, avstemmingsstatus, avstemmingsdato, belop_teller, belop_nevner, antall_teller, antall_nevner)
    VALUES
        --del a
        (pos5_1id, tran5_id, v5000_acc_id, 'Lønn til ansatte', 'lønnsutbetaling', 'n', NULL, 4500000, 100, 0, 1),
        (pos5_2id, tran5_id, v1920_acc_id, 'Bankinnskudd', 'lønnsutbetaling', 'y', '2026-04-10', -3300000, 100, 0, 1),
        (pos5_3id, tran5_id, v2600_acc_id, 'Forskuddstrekk', 'lønnsutbetaling', 'y', '2026-04-10', -1200000, 100, 0, 1),
        --del b
        (pos5_4id, tran5_id, v5400_acc_id, 'Arbeidsgiveravgift', 'arbeidsgiveravgift', 'y', '2026-04-10', 634500, 100, 0, 1),
        (pos5_5id, tran5_id, v2780_acc_id, 'Skyldig arbeidsgiveravgift', 'arbeidsgiveravgift', 'y', '2026-04-10', -634500, 100, 0, 1);

    --scenario6
    INSERT INTO transaksjoner(guid, bok_guid, valuta_guid, bilagsnummer, bilagsdato, posteringsdato, registreringsdato, beskrivelse, kilde, periode_guid)
    VALUES
        (tran6_id, val_bok_id, nok_id, '6', '2026-04-10', '2026-04-10', CURRENT_TIMESTAMP, 'Bedriften kjøper 10 aksjer i Apple Inc.', 'manuell', apr_per);

    INSERT INTO posteringer(guid, transaksjon_guid, konto_guid, tekst, handling, avstemmingsstatus, avstemmingsdato, belop_teller, belop_nevner, antall_teller, antall_nevner)
    VALUES
        (pos6_1id, tran6_id, v1350_acc_id, 'Aksjer i utenlandske selskaper', 'kjop_aksjer', 'y', '2026-04-10', 1837500, 100, 10, 1),
        (pos6_2id, tran6_id, v1920_acc_id, 'Bankinnskudd', 'kjop_aksjer', 'y', '2026-04-10', -1837500, 100, 0, 1);

    --scenario7
    INSERT INTO transaksjoner(guid, bok_guid, valuta_guid, bilagsnummer, bilagsdato, posteringsdato, registreringsdato, beskrivelse, kilde, periode_guid)
    VALUES
        (tran7_id, val_bok_id, nok_id, '7', '2026-04-10', '2026-04-10', CURRENT_TIMESTAMP, 'Betaling av MVA til staten (avregning)', 'manuell', apr_per);

    INSERT INTO posteringer(guid, transaksjon_guid, konto_guid, tekst, handling, avstemmingsstatus, avstemmingsdato, belop_teller, belop_nevner, antall_teller, antall_nevner)
    VALUES
        (pos7_1id, tran7_id, v2700_acc_id, 'Utgående MVA', 'mva_avregning', 'y', '2026-04-10', 1250000, 100, 0, 1),
        (pos7_2id, tran7_id, v2710_acc_id, 'Inngående MVA', 'mva_avregning', 'y', '2026-04-10', -87500, 100, 0, 1),
        (pos7_4id, tran7_id, v1920_acc_id, 'Bankinnskudd', 'mva_avregning', 'y', '2026-04-10', -1162500, 100, 0, 1);

    --scenario8
    --del a
    INSERT INTO transaksjoner(guid, bok_guid, valuta_guid, bilagsnummer, bilagsdato, posteringsdato, registreringsdato, beskrivelse, kilde, periode_guid)
    VALUES
        (tran8_1id, val_bok_id, nok_id, '8A', '2026-04-10', '2026-04-10',  CURRENT_TIMESTAMP, 'Fakturering til kunde i SEK', 'manuell', apr_per);

    INSERT INTO posteringer(guid, transaksjon_guid, konto_guid, tekst, handling, avstemmingsstatus, avstemmingsdato, belop_teller, belop_nevner, antall_teller, antall_nevner)
    VALUES
        (pos8_1id, tran8_1id, v1500_acc_id, 'Kundefordringer (SEK)', 'fakturering', 'n', NULL, 5100000, 100, 0, 1),
        (pos8_2id, tran8_1id, v3100_acc_id, 'Salgsinntekt, tjenester', 'fakturering', 'n', NULL, -5100000, 100, 0, 1);

    --del b
    INSERT INTO transaksjoner(guid, bok_guid, valuta_guid, bilagsnummer, bilagsdato, posteringsdato, registreringsdato, beskrivelse, kilde, periode_guid)
    VALUES
        (tran8_2id, val_bok_id, nok_id, '8B', '2026-05-10', '2026-05-10', CURRENT_TIMESTAMP, 'Innbetaling fra Göteborg Tech AB med valutatap', 'manuell', mai_per);

    INSERT INTO posteringer(guid, transaksjon_guid, konto_guid, tekst, handling, avstemmingsstatus, avstemmingsdato, belop_teller, belop_nevner, antall_teller, antall_nevner)
    VALUES
        (pos8_3id, tran8_2id, v1920_acc_id, 'Bankinnskudd', 'innbetaling', 'y', '2026-05-10', 4900000, 100, 0, 1),
        (pos8_4id, tran8_2id, v8160_acc_id, 'Valutatap (disagio)', 'valutaoppgjor', 'y', '2026-05-10', 200000, 100, 0, 1),
        (pos8_5id, tran8_2id, v1500_acc_id, 'Kundefordringer (SEK)', 'innbetaling', 'y', '2026-05-10', -5100000, 100, 0, 1);

END;
$$;