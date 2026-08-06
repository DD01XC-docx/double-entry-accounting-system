-- A.1 Vis hele kontoplanen. Skriv en spørring som henter kontonummer, navn og kontoklasse for alle kontoer som har et kontonummer. Sorter resultatet etter kontonummer.
SELECT kontonummer, navn, kontoklasse
FROM kontoer
WHERE kontonummer IS NOT NULL
ORDER BY kontonummer;

-- A.2 Vis alle kontoklasser. Skriv en spørring som henter kode, navn og type (`BALANSE`/`RESULTAT`) for alle de åtte kontoklassene. Sorter etter klassenummer.
SELECT klasse_nr AS kode, navn, type
FROM kontoklasser
ORDER BY klasse_nr;

-- A.3 Koble kontoer med klasser. Skriv en spørring som viser kontonummer, kontonavn og navnet på kontoklassen kontoen tilhører. Bruk en `JOIN`.
SELECT k.kontonummer, k.navn AS kontonavn, kk.navn AS kontoklasse
FROM kontoer k
         JOIN kontoklasser kk ON kk.klasse_nr = k.kontoklasse
WHERE k.kontonummer IS NOT NULL
ORDER BY k.kontonummer;

-- B.1 Antall posteringer per transaksjon. Skriv en spørring som viser bilagsnummer, beskrivelse og bilagsdato for hver transaksjon, sammen med antall posteringer den inneholder. Sorter etter dato.
SELECT
    t.bilagsnummer,
    t.beskrivelse,
    t.bilagsdato,
    COUNT(p.guid) AS antall_posteringer
FROM transaksjoner t
         JOIN posteringer p ON p.transaksjon_guid = t.guid
GROUP BY t.guid, t.bilagsnummer, t.beskrivelse, t.bilagsdato
ORDER BY t.bilagsdato, t.bilagsnummer;

-- B.2 Saldo per konto. Skriv en spørring som beregner og viser den totale saldoen i kroner for hver konto som har posteringer. Vis kontonummer, navn og saldo. Sorter etter kontonummer.
SELECT
    k.kontonummer,
    k.navn,
    SUM(p.belop_teller::numeric / p.belop_nevner) AS saldo
FROM kontoer k
         JOIN posteringer p ON p.konto_guid = k.guid
WHERE k.kontonummer IS NOT NULL
GROUP BY k.guid, k.kontonummer, k.navn
ORDER BY k.kontonummer;

-- C.1 Finn MVA-pliktige eller placeholder-kontoer. Skriv en spørring som finner alle kontoer som enten er MVA-pliktige (`mva_pliktig = TRUE`) ELLER er en placeholder-konto (`er_placeholder = TRUE`).
SELECT kontonummer, navn, mva_pliktig, er_placeholder
FROM kontoer
WHERE mva_pliktig OR er_placeholder
ORDER BY kontonummer NULLS FIRST, navn;

-- C.2 Vis lønnstransaksjonen med debet/kredit. Skriv en spørring som henter alle posteringer relatert til lønn (der transaksjonensbeskrivelse inneholder 'lønn').
-- Vis transaksjonsbeskrivelse, dato, kontonummer, kontonavn, beløp og en egen kolonne som sier 'Debet' eller 'Kredit' basert på fortegnet til beløpet.
SELECT
    t.beskrivelse AS transaksjonsbeskrivelse,
    t.bilagsdato,
    k.kontonummer,
    k.navn AS kontonavn,
    p.belop_teller::numeric / p.belop_nevner AS belop,
    CASE
        WHEN p.belop_teller >= 0 THEN 'Debet'
        ELSE 'Kredit'
        END AS debet_kredit
FROM transaksjoner t
         JOIN posteringer p ON p.transaksjon_guid = t.guid
         JOIN kontoer k ON k.guid = p.konto_guid
WHERE t.beskrivelse ILIKE '%lønn%'
ORDER BY t.bilagsdato, k.kontonummer;

-- C.3 Antall kontoer per klasse. Skriv en spørring som viser antall reelle driftskontoer i hver av de åtte kontoklassene.
-- Vis også hvor mange av disse som er markert som MVA-pliktige. Bruk `LEFT JOIN` for å inkludere klasser uten kontoer.
SELECT
    kk.klasse_nr,
    kk.navn,
    COUNT(k.guid) AS antall_kontoer,
    COUNT(*) FILTER (WHERE k.mva_pliktig) AS antall_mva_pliktige
FROM kontoklasser kk
         LEFT JOIN kontoer k
                   ON k.kontoklasse = kk.klasse_nr
                       AND k.er_placeholder = FALSE
                       AND k.kontonummer IS NOT NULL
GROUP BY kk.klasse_nr, kk.navn
ORDER BY kk.klasse_nr;

-- C.4 Saldo for alle eiendelskontoer. Skriv en spørring som viser saldoen for alle reelle eiendelskontoer (klasse 1), inkludert de som har null i saldo. Bruk `LEFT JOIN`.
SELECT
    k.kontonummer,
    k.navn,
    COALESCE(SUM(p.belop_teller::numeric / p.belop_nevner), 0) AS saldo
FROM kontoer k
         LEFT JOIN posteringer p ON p.konto_guid = k.guid
WHERE k.kontoklasse = 1
  AND k.er_placeholder = FALSE
  AND k.kontonummer IS NOT NULL
GROUP BY k.guid, k.kontonummer, k.navn
ORDER BY k.kontonummer;

-- C.5 Finn ubalanserte transaksjoner. Skriv en spørring som verifiserer dobbelt bokholderi-prinsippet.
-- Spørringen skal finne alle transaksjoner der summen av `belop_teller` for alle tilhørende posteringer *ikke* er 0.
-- Spørringen skal returnere et tomt resultat hvis databasen er i balanse.
SELECT
    t.guid,
    t.bilagsnummer,
    t.beskrivelse,
    SUM(p.belop_teller) AS sum_belop_teller
FROM transaksjoner t
         JOIN posteringer p ON p.transaksjon_guid = t.guid
GROUP BY t.guid, t.bilagsnummer, t.beskrivelse
HAVING SUM(p.belop_teller) <> 0;

-- D.1 Vis alle MVA-beregninger. Skriv en spørring som henter alle MVA-linjer og kobler dem med MVA-koden og transaksjonen de tilhører.
-- Vis MVA-kode, grunnlag, MVA-beløp og transaksjonsbeskrivelse.
SELECT
    mk.kode AS mva_kode,
    ml.grunnlag_teller::numeric / ml.grunnlag_nevner AS grunnlag,
    ml.mva_belop_teller::numeric / ml.mva_belop_nevner AS mva_belop,
    t.beskrivelse AS transaksjonsbeskrivelse
FROM mva_linjer ml
         JOIN mva_koder mk ON mk.guid = ml.mva_kode_guid
         JOIN transaksjoner t ON t.guid = ml.transaksjon_guid
ORDER BY t.bilagsdato, mk.kode;

-- D.2 Vis alle valutakurser. Skriv en spørring som viser alle registrerte valutakurser. Vis 'fra'-valuta, 'til'-valuta, kurs og dato.
-- Sorter etter nyeste kurs først.
SELECT
    fv.kode AS fra_valuta,
    tv.kode AS til_valuta,
    vk.kurs_teller::numeric / vk.kurs_nevner AS kurs,
    vk.dato
FROM valutakurser vk
         JOIN valutaer fv ON fv.guid = vk.fra_valuta_guid
         JOIN valutaer tv ON tv.guid = vk.til_valuta_guid
ORDER BY vk.dato DESC;

-- D.3 Antall transaksjoner per periode. Skriv en spørring som viser antall transaksjoner i hver regnskapsperiode som har transaksjoner.
-- Vis periodenavn, datoer, status og antall transaksjoner.
SELECT
    rp.navn,
    rp.fra_dato,
    rp.til_dato,
    rp.status,
    COUNT(t.guid) AS antall_transaksjoner
FROM regnskapsperioder rp
         JOIN transaksjoner t ON t.periode_guid = rp.guid
GROUP BY rp.guid, rp.navn, rp.fra_dato, rp.til_dato, rp.status
ORDER BY rp.fra_dato;

-- D.4 Total saldo per kontoklasse. Skriv en spørring som beregner den totale saldoen for hver kontoklasse. Vis klassenummer, klassenavn, type og totalsaldo.
SELECT
    kk.klasse_nr,
    kk.navn,
    kk.type,
    COALESCE(SUM(p.belop_teller::numeric / p.belop_nevner), 0) AS totalsaldo
FROM kontoklasser kk
         LEFT JOIN kontoer k ON k.kontoklasse = kk.klasse_nr
         LEFT JOIN posteringer p ON p.konto_guid = k.guid
GROUP BY kk.klasse_nr, kk.navn, kk.type
ORDER BY kk.klasse_nr;

-- D.5 Detaljert analyse av resultatkontoer. Skriv en spørring som viser en detaljert analyse for alle resultatkontoer (klasse 3-8).
-- Vis kontonummer, navn, antall posteringer, netto saldo, total debet, total kredit og gjennomsnittlig transaksjonsbeløp (absoluttverdi).
SELECT
    k.kontonummer,
    k.navn,
    COUNT(p.guid) AS antall_posteringer,
    COALESCE(SUM(p.belop_teller::numeric / p.belop_nevner), 0) AS netto_saldo,
    COALESCE(SUM(p.belop_teller::numeric / p.belop_nevner)
             FILTER (WHERE p.belop_teller > 0), 0) AS total_debet,
    COALESCE(SUM(ABS(p.belop_teller::numeric / p.belop_nevner))
             FILTER (WHERE p.belop_teller < 0), 0) AS total_kredit,
    COALESCE(AVG(ABS(p.belop_teller::numeric / p.belop_nevner)), 0) AS gjennomsnittlig_transaksjonsbelop
FROM kontoer k
         LEFT JOIN posteringer p ON p.konto_guid = k.guid
WHERE k.kontoklasse BETWEEN 3 AND 8
  AND k.er_placeholder = FALSE
  AND k.kontonummer IS NOT NULL
GROUP BY k.guid, k.kontonummer, k.navn
ORDER BY k.kontonummer;