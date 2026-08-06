BEGIN;

 INSERT INTO transaksjoner(guid, bok_guid, valuta_guid, bilagsnummer, bilagsdato, posteringsdato, registreringsdato, beskrivelse, kilde, periode_guid)
    VALUES
    ('TEST_TRAN_1', 
    (SELECT guid FROM boker LIMIT 1), 
    (SELECT guid FROM valutaer WHERE kode = 'NOK'),
    '2',
    '2026-04-10',
    '2026-04-10',
    CURRENT_TIMESTAMP,
    'Transaksjon-eksempel',
    'manuell',
    (SELECT guid FROM regnskapsperioder WHERE navn LIKE 'April%' LIMIT 1)
    );
INSERT INTO posteringer(guid, transaksjon_guid, konto_guid, tekst, handling, avstemmingsstatus, avstemmingsdato, belop_teller, belop_nevner, antall_teller, antall_nevner)
    VALUES
        ('TEST_POS_1',
        'TEST_TRAN_1',
        (SELECT guid FROM kontoer WHERE kontonummer = 1920),
        'Postering-eksempel',
        'salg',
        'n',
        NULL,
        1000000,
        100,
        0,
        1);

SELECT 'verifikasjon før rollback' AS status, bilagsnummer, beskrivelse
FROM transaksjoner
WHERE guid = 'TEST_TRAN_1';

ROLLBACK;

SELECT 'verifikasjon etter rollback' AS status, bilagsnummer, beskrivelse
FROM transaksjoner
WHERE guid = 'TEST_TRAN_1';
