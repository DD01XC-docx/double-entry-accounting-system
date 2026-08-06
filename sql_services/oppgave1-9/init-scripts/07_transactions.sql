--scenario a - tillat transaksjon
BEGIN;

    DO $$
    DECLARE

    v6560_acc_id CHAR(32);
    v2400_acc_id CHAR(32);
    v2710_acc_id CHAR(32);

    s_postering1_id CHAR(32) := REPLACE(gen_random_uuid()::text, '-', '');
    s_postering2_id CHAR(32) := REPLACE(gen_random_uuid()::text, '-', '');
    s_postering3_id CHAR(32) := REPLACE(gen_random_uuid()::text, '-', '');

   

    val_bok_id CHAR(32);
    nok_id CHAR(32);
    apr_guid CHAR(32);
    success_transaksjon_guid CHAR(32) := '1F1F1F1F1F1F1F1F1F1F1F1F1F1F1F1F';
    
    v_sum_check BIGINT;

    BEGIN

    SELECT guid INTO STRICT val_bok_id FROM boker LIMIT 1;
    SELECT guid INTO STRICT nok_id FROM valutaer WHERE kode = 'NOK';
    SELECT guid INTO STRICT apr_guid FROM regnskapsperioder WHERE fra_dato = '2026-04-01';

    SELECT guid INTO STRICT v6560_acc_id FROM kontoer WHERE kontonummer = 6560;
    SELECT guid INTO STRICT v2400_acc_id FROM kontoer WHERE kontonummer = 2400;
    SELECT guid INTO STRICT v2710_acc_id FROM kontoer WHERE kontonummer = 2710;

    INSERT INTO transaksjoner(guid, bok_guid, valuta_guid, bilagsnummer, bilagsdato, posteringsdato, registreringsdato, beskrivelse, kilde, periode_guid) 
    VALUES
        (success_transaksjon_guid, val_bok_id, nok_id, 'SUCCESS_task7', '2026-04-10', '2026-04-10', CURRENT_TIMESTAMP, 'Kjøp av kontorrekvisita', 'manuell', apr_guid);

    INSERT INTO posteringer(guid, transaksjon_guid, konto_guid, tekst, handling, avstemmingsstatus, avstemmingsdato, belop_teller, belop_nevner, antall_teller, antall_nevner)
    VALUES
        (s_postering1_id, success_transaksjon_guid, v6560_acc_id, 'Rekvisita', 'kjop', 'n', CURRENT_TIMESTAMP, 200000, 100, 0, 1),
        (s_postering3_id, success_transaksjon_guid, v2710_acc_id, 'Inngående MVA', 'kjop', 'n', CURRENT_TIMESTAMP, 50000, 100, 0, 1),
        (s_postering2_id, success_transaksjon_guid, v2400_acc_id, 'Leverandørgjeld', 'kjop', 'n', CURRENT_TIMESTAMP, -250000, 100, 0, 1);

    SELECT  COALESCE(SUM(belop_teller), 0)
    INTO v_sum_check
    FROM posteringer
    WHERE transaksjon_guid = success_transaksjon_guid;

    IF v_sum_check <> 0 THEN 
        RAISE EXCEPTION 'Scenario A mislyket: transaksjonen er ikke balansert.';
    END IF;

    RAISE NOTICE 'Scenario A. Transakjonen er balansert.';
    RAISE NOTICE 'Scenario A. Både transaksjonen og posteringer ble lagret.';
    END $$;
    
COMMIT;

--scenario b - ikke tillat transaksjon med rollback
BEGIN; 

    DO $$
    DECLARE
    -- guid for new rows:
   failed_trans_guid CHAR(32) := '2F2F2F2F2F2F2F2F2F2F2F2F2F2F2F2F';

    f_postering1_id CHAR(32) := REPLACE(gen_random_uuid()::text, '-', '');
    f_postering2_id CHAR(32) := REPLACE(gen_random_uuid()::text, '-', '');
    f_postering3_id CHAR(32) := REPLACE(gen_random_uuid()::text, '-', '');

    -- guid for existing rows:
    v_book_guid CHAR(32); 
    nok_id CHAR(32);
    apr_guid CHAR(32);
    v6560_acc_id CHAR(32);
    v2400_acc_id CHAR(32);
    v2710_acc_id CHAR(32);

    -- invalid konto id
    ugyldig_konto_id CHAR(32) := 'FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF';

    BEGIN
    -- fetch guidfrom tables:
    SELECT guid INTO STRICT v_book_guid FROM boker LIMIT 1;
    SELECT guid INTO STRICT nok_id FROM valutaer WHERE kode = 'NOK';
    SELECT guid INTO STRICT apr_guid FROM regnskapsperioder WHERE fra_dato = '2026-04-01';

    SELECT guid INTO STRICT v6560_acc_id FROM kontoer WHERE kontonummer = 6560;
    SELECT guid INTO STRICT v2400_acc_id FROM kontoer WHERE kontonummer = 2400;
    SELECT guid INTO STRICT v2710_acc_id FROM kontoer WHERE kontonummer = 2710;

    INSERT INTO transaksjoner (guid, bok_guid, valuta_guid, bilagsnummer, bilagsdato, posteringsdato, registreringsdato, beskrivelse, kilde, periode_guid) 
    VALUES
    (failed_trans_guid, v_book_guid, nok_id, 'BILAG_feil_opp7', '2026-04-10', '2026-04-10', CURRENT_TIMESTAMP, 'Kjøp av kontorrekvisita', 'manuell', apr_guid);

    INSERT INTO posteringer(guid, transaksjon_guid, konto_guid, tekst, handling, avstemmingsstatus, avstemmingsdato, belop_teller, belop_nevner, antall_teller, antall_nevner)
    VALUES
        (f_postering1_id, failed_trans_guid, v6560_acc_id, 'Rekvisita', 'kjop', 'n', CURRENT_TIMESTAMP, 200000, 100, 0, 1),
        (f_postering2_id, failed_trans_guid, v2400_acc_id, 'Leverandørgjeld', 'kjop', 'n', CURRENT_TIMESTAMP, -250000, 100, 0, 1),
        (f_postering3_id, failed_trans_guid, ugyldig_konto_id, 'Inngående MVA', 'kjop', 'n', CURRENT_TIMESTAMP, 50000, 100, 0, 1);

    EXCEPTION 

        WHEN NO_DATA_FOUND THEN 
            RAISE NOTICE 'FEIL: Et nødvendig oppslag returnerte ingen rad (konto, valuta eller periode mangler).';
        RAISE;

        WHEN foreign_key_violation THEN
        RAISE NOTICE 'FEIL FANGET: Fremmednøkkelbrudd — konto_guid "%" finnes ikke i Kontoer.', ugyldig_konto_id;
        RAISE NOTICE 'ROLLBACK vil utføres automatisk for hele transaksjonen.';
        RAISE;

        WHEN OTHERS THEN
        RAISE NOTICE 'UVENTET FEIL: SQLSTATE=%, MELDING=%', SQLSTATE, SQLERRM;
        RAISE;

    END $$;

    ROLLBACK;

    \echo '--- Verifisering etter ROLLBACK ---'

    SELECT
    CASE WHEN COUNT(*) = 0
         THEN 'OK: BILAG_feil_opp7 finnes IKKE i databasen (ROLLBACK virket)'
         ELSE 'FEIL: BILAG_feil_opp7 ble lagret til tross for ROLLBACK!'
    END AS rollback_status
FROM transaksjoner
WHERE bilagsnummer = 'BILAG_feil_opp7';
    


ROLLBACK;

