# Rapport

---

## Oppgave 1: Implementasjon av datamodellen, mermaid-diagrammet og normalform

1.1 For å bygge diagrammet, valgte vi først ut de viktigste entitetene som utgjør kjernesystemet i regnskapsmodellen. Disse entitetene er nødvendige for å kunne registrere transaksjoner og posteringer i henhold til prinsippet om dobbelt bokholderi.
I første steg viser vi kun de sentrale entitetene i modellen, uten attributter og relasjoner, for å gi en oversikt over strukturen. Disse danner grunnlaget for resten av datamodellen.

Mermaid kode:

```mermaid
erDiagram
    BOKER
    VALUTAER
    VALUTAKURSER
    KONTOKLASSER
    KONTOER
    REGNSKAPSPERIODER
    TRANSAKSJONER
    POSTERINGER
```

1.2 Videre la vi til attributter samt PK og FK for de sentrale entitetene:

```mermaid
erDiagram

    BOKER {
        CHAR(32) guid PK
        TEXT navn
        TEXT organisasjonsnr
        TEXT adresse
        CHAR(32) rot_konto_guid FK
        DATE regnskapsaar
    }

    VALUTAER {
        CHAR(32) guid PK
        TEXT kode
        TEXT navn
        INTEGER desimaler
        INTEGER hent_kurs_flag
        TEXT kurs_kilde
    }

    VALUTAKURSER {
        CHAR(32) guid PK
        CHAR(32) fra_valuta_guid FK
        CHAR(32) til_valuta_guid FK
        TIMESTAMP dato
        TEXT kilde
        TEXT type
        BIGINT kurs_teller
        BIGINT kurs_nevner
    }

    KONTOKLASSER {
        INTEGER klasse_nr PK
        TEXT navn
        TEXT type
        TEXT normal_saldo
        TEXT beskrivelse
    }

    KONTOER {
        CHAR(32) guid PK
        CHAR(32) bok_guid FK
        CHAR(32) overordnet_guid FK
        CHAR(32) valuta_guid FK
        INTEGER kontonummer
        INTEGER kontoklasse_nr FK
        TEXT gnucash_type
        TEXT navn
        TEXT beskrivelse
        INTEGER er_placeholder
        INTEGER er_skjult
        INTEGER mva_pliktig
    }

    REGNSKAPSPERIODER {
        CHAR(32) guid PK
        CHAR(32) bok_guid FK
        TEXT navn
        DATE fra_dato
        DATE til_dato
        TEXT status
    }

    TRANSAKSJONER {
        CHAR(32) guid PK
        CHAR(32) bok_guid FK
        CHAR(32) valuta_guid FK
        TEXT bilagsnummer
        DATE bilagsdato
        TIMESTAMP posteringsdato
        TIMESTAMP registreringsdato
        TEXT beskrivelse
        TEXT kilde
        CHAR(32) periode_guid FK
    }

    POSTERINGER {
        CHAR(32) guid PK
        CHAR(32) transaksjon_guid FK
        CHAR(32) konto_guid FK
        TEXT tekst
        TEXT handling
        TEXT avstemmingsstatus
        DATE avstemmingsdato
        BIGINT belop_teller
        BIGINT belop_nevner
        BIGINT antall_teller
        BIGINT antall_nevner
    }
```

1.3 Etter å ha etablert kjernemodellen med sentrale entiteter, utvidet vi modellen med støtte for merverdiavgift (MVA). MVA-koder definerer ulike MVA-satser og typer, mens MVA-linjer lagrer beregnet MVA for hver transaksjon. Dette gjør modellen mer realistisk og bedre tilpasset kravene i et regnskapssystem.

```mermaid
erDiagram

    BOKER {
        CHAR(32) guid PK
        TEXT navn
        TEXT organisasjonsnr
        TEXT adresse
        CHAR(32) rot_konto_guid FK
        DATE regnskapsaar
    }

    VALUTAER {
        CHAR(32) guid PK
        TEXT kode
        TEXT navn
        INTEGER desimaler
        INTEGER hent_kurs_flag
        TEXT kurs_kilde
    }

    VALUTAKURSER {
        CHAR(32) guid PK
        CHAR(32) fra_valuta_guid FK
        CHAR(32) til_valuta_guid FK
        TIMESTAMP dato
        TEXT kilde
        TEXT type
        BIGINT kurs_teller
        BIGINT kurs_nevner
    }

    KONTOKLASSER {
        INTEGER klasse_nr PK
        TEXT navn
        TEXT type
        TEXT normal_saldo
        TEXT beskrivelse
    }

    KONTOER {
        CHAR(32) guid PK
        CHAR(32) bok_guid FK
        CHAR(32) overordnet_guid FK
        CHAR(32) valuta_guid FK
        INTEGER kontonummer
        INTEGER kontoklasse_nr FK
        TEXT gnucash_type
        TEXT navn
        TEXT beskrivelse
        INTEGER er_placeholder
        INTEGER er_skjult
        INTEGER mva_pliktig
        CHAR(32) mva_kode_guid FK
    }

    REGNSKAPSPERIODER {
        CHAR(32) guid PK
        CHAR(32) bok_guid FK
        TEXT navn
        DATE fra_dato
        DATE til_dato
        TEXT status
    }

    TRANSAKSJONER {
        CHAR(32) guid PK
        CHAR(32) bok_guid FK
        CHAR(32) valuta_guid FK
        TEXT bilagsnummer
        DATE bilagsdato
        TIMESTAMP posteringsdato
        TIMESTAMP registreringsdato
        TEXT beskrivelse
        TEXT kilde
        CHAR(32) periode_guid FK
    }

    POSTERINGER {
        CHAR(32) guid PK
        CHAR(32) transaksjon_guid FK
        CHAR(32) konto_guid FK
        TEXT tekst
        TEXT handling
        TEXT avstemmingsstatus
        DATE avstemmingsdato
        BIGINT belop_teller
        BIGINT belop_nevner
        BIGINT antall_teller
        BIGINT antall_nevner
    }

    MVA_KODER {
        CHAR(32) guid PK
        TEXT kode
        TEXT navn
        TEXT type
        BIGINT sats_teller
        BIGINT sats_nevner
        CHAR(32) mva_konto_guid FK
        INTEGER aktiv
    }

    MVA_LINJER {
        CHAR(32) guid PK
        CHAR(32) transaksjon_guid FK
        CHAR(32) mva_kode_guid FK
        BIGINT grunnlag_teller
        BIGINT grunnlag_nevner
        BIGINT mva_belop_teller
        BIGINT mva_belop_nevner
    }
```

1.4 Etter at entiteter og attributer var definert, la vi til relasjoner mellom tabellene. Relasjonene viser hvordan entitetene henger sammen i regnskapssystemet. For eksempel, har en bok flere kontoer, regnspasperioder og transaksjoner. En transasjon består av flere posteringer. Vi la også inn relasjoner for valuta, kontoklasser og MVA, slik at modellen i større grad gjenspeiler strukturen i et faktisk regnskapssystem.


```mermaid
erDiagram

    BOKER {
        CHAR(32) guid PK
        TEXT navn
        TEXT organisasjonsnr
        TEXT adresse
        CHAR(32) rot_konto_guid FK
        DATE regnskapsaar
    }

    VALUTAER {
        CHAR(32) guid PK
        TEXT kode
        TEXT navn
        INTEGER desimaler
        INTEGER hent_kurs_flag
        TEXT kurs_kilde
    }

    VALUTAKURSER {
        CHAR(32) guid PK
        CHAR(32) fra_valuta_guid FK
        CHAR(32) til_valuta_guid FK
        TIMESTAMP dato
        TEXT kilde
        TEXT type
        BIGINT kurs_teller
        BIGINT kurs_nevner
    }

    KONTOKLASSER {
        INTEGER klasse_nr PK
        TEXT navn
        TEXT type
        TEXT normal_saldo
        TEXT beskrivelse
    }

    KONTOER {
        CHAR(32) guid PK
        CHAR(32) bok_guid FK
        CHAR(32) overordnet_guid FK
        CHAR(32) valuta_guid FK
        INTEGER kontonummer
        INTEGER kontoklasse_nr FK
        TEXT gnucash_type
        TEXT navn
        TEXT beskrivelse
        INTEGER er_placeholder
        INTEGER er_skjult
        INTEGER mva_pliktig
        CHAR(32) mva_kode_guid FK
    }

    REGNSKAPSPERIODER {
        CHAR(32) guid PK
        CHAR(32) bok_guid FK
        TEXT navn
        DATE fra_dato
        DATE til_dato
        TEXT status
    }

    TRANSAKSJONER {
        CHAR(32) guid PK
        CHAR(32) bok_guid FK
        CHAR(32) valuta_guid FK
        TEXT bilagsnummer
        DATE bilagsdato
        TIMESTAMP posteringsdato
        TIMESTAMP registreringsdato
        TEXT beskrivelse
        TEXT kilde
        CHAR(32) periode_guid FK
    }

    POSTERINGER {
        CHAR(32) guid PK
        CHAR(32) transaksjon_guid FK
        CHAR(32) konto_guid FK
        TEXT tekst
        TEXT handling
        TEXT avstemmingsstatus
        DATE avstemmingsdato
        BIGINT belop_teller
        BIGINT belop_nevner
        BIGINT antall_teller
        BIGINT antall_nevner
    }

    MVA_KODER {
        CHAR(32) guid PK
        TEXT kode
        TEXT navn
        TEXT type
        BIGINT sats_teller
        BIGINT sats_nevner
        CHAR(32) mva_konto_guid FK
        INTEGER aktiv
    }

    MVA_LINJER {
        CHAR(32) guid PK
        CHAR(32) transaksjon_guid FK
        CHAR(32) mva_kode_guid FK
        BIGINT grunnlag_teller
        BIGINT grunnlag_nevner
        BIGINT mva_belop_teller
        BIGINT mva_belop_nevner
    }

    BOKER ||--o{ KONTOER : har
    KONTOER ||--o| BOKER : er_rotkonto_for
    BOKER ||--o{ REGNSKAPSPERIODER : har
    BOKER ||--o{ TRANSAKSJONER : inneholder

    KONTOKLASSER ||--o{ KONTOER : klassifiserer

    KONTOER ||--o{ KONTOER : overordnet_for
    KONTOER ||--o{ POSTERINGER : brukes_i

    VALUTAER ||--o{ KONTOER : brukes_av
    VALUTAER ||--o{ TRANSAKSJONER : brukes_i
    VALUTAER ||--o{ VALUTAKURSER : fra_valuta
    VALUTAER ||--o{ VALUTAKURSER : til_valuta

    REGNSKAPSPERIODER ||--o{ TRANSAKSJONER : gjelder_for

    TRANSAKSJONER ||--o{ POSTERINGER : inneholder
    TRANSAKSJONER ||--o{ MVA_LINJER : har

    MVA_KODER ||--o{ MVA_LINJER : brukes_i
    MVA_KODER ||--o{ KONTOER : brukes_av
    KONTOER ||--o{ MVA_KODER : posteres_pa

```

1.5 Utvidelse av datamodellen med flere entiteter 

Etter at kjernemodellen med grunnleggende entiteter, attributter, nøkler og relasjoner var på plass, utvidet vi datamodellen med flere tabeller. Disse tabellene dekker funksjonalitet som budsjettering, planlagte transaksjoner, kunder, leverandører, fakturering, betalingsbetingelser og lot-håndtering.

```mermaid
erDiagram

    BOKER {
        CHAR(32) guid PK
        TEXT navn
        TEXT organisasjonsnr
        TEXT adresse
        CHAR(32) rot_konto_guid FK
        DATE regnskapsaar
    }

    VALUTAER {
        CHAR(32) guid PK
        TEXT kode
        TEXT navn
        INTEGER desimaler
        INTEGER hent_kurs_flag
        TEXT kurs_kilde
    }

    VALUTAKURSER {
        CHAR(32) guid PK
        CHAR(32) fra_valuta_guid FK
        CHAR(32) til_valuta_guid FK
        TIMESTAMP dato
        TEXT kilde
        TEXT type
        BIGINT kurs_teller
        BIGINT kurs_nevner
    }

    KONTOKLASSER {
        INTEGER klasse_nr PK
        TEXT navn
        TEXT type
        TEXT normal_saldo
        TEXT beskrivelse
    }

    KONTOER {
        CHAR(32) guid PK
        CHAR(32) bok_guid FK
        CHAR(32) overordnet_guid FK
        CHAR(32) valuta_guid FK
        INTEGER kontonummer
        INTEGER kontoklasse_nr FK
        TEXT gnucash_type
        TEXT navn
        TEXT beskrivelse
        INTEGER er_placeholder
        INTEGER er_skjult
        INTEGER mva_pliktig
        CHAR(32) mva_kode_guid FK
    }

    REGNSKAPSPERIODER {
        CHAR(32) guid PK
        CHAR(32) bok_guid FK
        TEXT navn
        DATE fra_dato
        DATE til_dato
        TEXT status
    }

    TRANSAKSJONER {
        CHAR(32) guid PK
        CHAR(32) bok_guid FK
        CHAR(32) valuta_guid FK
        TEXT bilagsnummer
        DATE bilagsdato
        TIMESTAMP posteringsdato
        TIMESTAMP registreringsdato
        TEXT beskrivelse
        TEXT kilde
        CHAR(32) periode_guid FK
    }

    POSTERINGER {
        CHAR(32) guid PK
        CHAR(32) transaksjon_guid FK
        CHAR(32) konto_guid FK
        TEXT tekst
        TEXT handling
        TEXT avstemmingsstatus
        DATE avstemmingsdato
        BIGINT belop_teller
        BIGINT belop_nevner
        BIGINT antall_teller
        BIGINT antall_nevner
    }

    MVA_KODER {
        CHAR(32) guid PK
        TEXT kode
        TEXT navn
        TEXT type
        BIGINT sats_teller
        BIGINT sats_nevner
        CHAR(32) mva_konto_guid FK
        INTEGER aktiv
    }

    MVA_LINJER {
        CHAR(32) guid PK
        CHAR(32) transaksjon_guid FK
        CHAR(32) mva_kode_guid FK
        BIGINT grunnlag_teller
        BIGINT grunnlag_nevner
        BIGINT mva_belop_teller
        BIGINT mva_belop_nevner
    }
        LOT {
        CHAR(32) guid PK
        CHAR(32) konto_guid FK
        TEXT beskrivelse
        INTEGER er_lukket
    }

    BUDSJETTER {
        CHAR(32) guid PK
        CHAR(32) bok_guid FK
        TEXT navn
        TEXT beskrivelse
        INTEGER antall_perioder
    }

    BUDSJETTLINJER {
        INTEGER id PK
        CHAR(32) budsjett_guid FK
        CHAR(32) konto_guid FK
        INTEGER periode_nr
        BIGINT belop_teller
        BIGINT belop_nevner
    }

    PLANLAGTE_TRANSAKSJONER {
        CHAR(32) guid PK
        CHAR(32) bok_guid FK
        TEXT navn
        INTEGER aktiv
        DATE startdato
        DATE sluttdato
        TEXT gjentakelse_type
        INTEGER gjentakelse_mult
        INTEGER auto_opprett
        DATE sist_opprettet
    }

    KUNDER {
        CHAR(32) guid PK
        CHAR(32) bok_guid FK
        TEXT kundenummer
        TEXT navn
        TEXT organisasjonsnr
        TEXT adresse
        TEXT epost
        CHAR(32) valuta_guid FK
        CHAR(32) betalingsbetingelse_guid FK
        CHAR(32) mva_kode_guid FK
        INTEGER aktiv
    }

    LEVERANDORER {
        CHAR(32) guid PK
        CHAR(32) bok_guid FK
        TEXT leverandornummer
        TEXT navn
        TEXT organisasjonsnr
        TEXT adresse
        TEXT epost
        CHAR(32) valuta_guid FK
        CHAR(32) betalingsbetingelse_guid FK
        INTEGER aktiv
    }

    FAKTURAER {
        CHAR(32) guid PK
        CHAR(32) bok_guid FK
        TEXT fakturanummer
        TEXT type
        CHAR(32) kunde_guid FK
        CHAR(32) leverandor_guid FK
        CHAR(32) valuta_guid FK
        DATE fakturadato
        DATE forfallsdato
        TIMESTAMP posteringsdato
        TEXT status
        CHAR(32) betalingsbetingelse_guid FK
        CHAR(32) transaksjon_guid FK
    }

    FAKTURALINJER {
        CHAR(32) guid PK
        CHAR(32) faktura_guid FK
        TEXT beskrivelse
        BIGINT antall_teller
        BIGINT antall_nevner
        BIGINT enhetspris_teller
        BIGINT enhetspris_nevner
        CHAR(32) inntekt_konto_guid FK
        CHAR(32) kostnad_konto_guid FK
        CHAR(32) mva_kode_guid FK
        INTEGER mva_inkludert
        BIGINT rabatt_teller
        BIGINT rabatt_nevner
    }

    BETALINGSBETINGELSER {
        CHAR(32) guid PK
        TEXT navn
        TEXT type
        INTEGER forfallsdager
        INTEGER kontantrabatt_dager
        BIGINT rabatt_teller
        BIGINT rabatt_nevner
    }

    BOKER ||--o{ KONTOER : har
    KONTOER ||--o| BOKER : er_rotkonto_for
    BOKER ||--o{ REGNSKAPSPERIODER : har
    BOKER ||--o{ TRANSAKSJONER : inneholder

    KONTOKLASSER ||--o{ KONTOER : klassifiserer

    KONTOER ||--o{ KONTOER : overordnet_for
    KONTOER ||--o{ POSTERINGER : brukes_i

    VALUTAER ||--o{ KONTOER : brukes_av
    VALUTAER ||--o{ TRANSAKSJONER : brukes_i
    VALUTAER ||--o{ VALUTAKURSER : fra_valuta
    VALUTAER ||--o{ VALUTAKURSER : til_valuta

    REGNSKAPSPERIODER ||--o{ TRANSAKSJONER : gjelder_for

    TRANSAKSJONER ||--o{ POSTERINGER : inneholder
    TRANSAKSJONER ||--o{ MVA_LINJER : har

    MVA_KODER ||--o{ MVA_LINJER : brukes_i
    MVA_KODER ||--o{ KONTOER : brukes_av
    KONTOER ||--o{ MVA_KODER : posteres_pa
```


1.6 Relasjoner for de nye entitetene

Etter at de nye entitetene var lagt til, beskrev vi relasjonene mellom dem og eksisterende tabellene i modellen. Relasjonene viser hvordan de nye funksjonene henger sammen med kjernestrukturen i regnskapssystemet. 

For eksempel er budsjetter knyttet til en bok, mens budsjettlinjer er knyttet både til et budsjett og til en konto. 

Planlagte transaksjoner er også koblet til en bok, siden de representerer fremtidige eller gjentakende transaksjoner innenfor samme regnskap. 

Videre ble kunder og leverandører knyttet til bok, valuta, og betalingsbetingelse.
 
Kunder og leverandører er knyttet til valutaer gjennom en fremmednøkkel (valuta_guid). Dette angir hvilken valuta som brukes som standard ved fakturering og betaling. For eksempel kan en kunde ha USD som standardvaluta, mens en leverandør kan bruke NOK eller SEK. 

Kunder og leverandører knyttet til betalingsbetingelser gjennom betalingsbetingelse_guid. Dette gjør det mulig å definere standard vilkår for betaling, som antall dager til forfall og eventuelle rabatter. Når en faktura opprettes, kan systemet automatisk bruke disse opplysningene til å beregne forfallsdato og betalingsvilkår.

Fakturaer ble koblet til kunder eller leverandører, og tilhørende fakturalinjer ble koblet til faktura, kontoer og MVA-koder. På denne måten viser modellen hvordan fakturering, betaling og bokføring henger sammen.


```mermaid

erDiagram

    BOKER {
        CHAR(32) guid PK
        TEXT navn
        TEXT organisasjonsnr
        TEXT adresse
        CHAR(32) rot_konto_guid FK
        DATE regnskapsaar
    }

    VALUTAER {
        CHAR(32) guid PK
        TEXT kode
        TEXT navn
        INTEGER desimaler
        INTEGER hent_kurs_flag
        TEXT kurs_kilde
    }

    VALUTAKURSER {
        CHAR(32) guid PK
        CHAR(32) fra_valuta_guid FK
        CHAR(32) til_valuta_guid FK
        TIMESTAMP dato
        TEXT kilde
        TEXT type
        BIGINT kurs_teller
        BIGINT kurs_nevner
    }

    KONTOKLASSER {
        INTEGER klasse_nr PK
        TEXT navn
        TEXT type
        TEXT normal_saldo
        TEXT beskrivelse
    }

    KONTOER {
        CHAR(32) guid PK
        CHAR(32) bok_guid FK
        CHAR(32) overordnet_guid FK
        CHAR(32) valuta_guid FK
        INTEGER kontonummer
        INTEGER kontoklasse_nr FK
        TEXT gnucash_type
        TEXT navn
        TEXT beskrivelse
        INTEGER er_placeholder
        INTEGER er_skjult
        INTEGER mva_pliktig
        CHAR(32) mva_kode_guid FK
    }

    REGNSKAPSPERIODER {
        CHAR(32) guid PK
        CHAR(32) bok_guid FK
        TEXT navn
        DATE fra_dato
        DATE til_dato
        TEXT status
    }

    TRANSAKSJONER {
        CHAR(32) guid PK
        CHAR(32) bok_guid FK
        CHAR(32) valuta_guid FK
        TEXT bilagsnummer
        DATE bilagsdato
        TIMESTAMP posteringsdato
        TIMESTAMP registreringsdato
        TEXT beskrivelse
        TEXT kilde
        CHAR(32) periode_guid FK
    }

    POSTERINGER {
        CHAR(32) guid PK
        CHAR(32) transaksjon_guid FK
        CHAR(32) konto_guid FK
        TEXT tekst
        TEXT handling
        TEXT avstemmingsstatus
        DATE avstemmingsdato
        BIGINT belop_teller
        BIGINT belop_nevner
        BIGINT antall_teller
        BIGINT antall_nevner
    }

    MVA_KODER {
        CHAR(32) guid PK
        TEXT kode
        TEXT navn
        TEXT type
        BIGINT sats_teller
        BIGINT sats_nevner
        CHAR(32) mva_konto_guid FK
        INTEGER aktiv
    }

    MVA_LINJER {
        CHAR(32) guid PK
        CHAR(32) transaksjon_guid FK
        CHAR(32) mva_kode_guid FK
        BIGINT grunnlag_teller
        BIGINT grunnlag_nevner
        BIGINT mva_belop_teller
        BIGINT mva_belop_nevner
    }
        LOT {
        CHAR(32) guid PK
        CHAR(32) konto_guid FK
        TEXT beskrivelse
        INTEGER er_lukket
    }

    BUDSJETTER {
        CHAR(32) guid PK
        CHAR(32) bok_guid FK
        TEXT navn
        TEXT beskrivelse
        INTEGER antall_perioder
    }

    BUDSJETTLINJER {
        INTEGER id PK
        CHAR(32) budsjett_guid FK
        CHAR(32) konto_guid FK
        INTEGER periode_nr
        BIGINT belop_teller
        BIGINT belop_nevner
    }

    PLANLAGTE_TRANSAKSJONER {
        CHAR(32) guid PK
        CHAR(32) bok_guid FK
        TEXT navn
        INTEGER aktiv
        DATE startdato
        DATE sluttdato
        TEXT gjentakelse_type
        INTEGER gjentakelse_mult
        INTEGER auto_opprett
        DATE sist_opprettet
    }

    KUNDER {
        CHAR(32) guid PK
        CHAR(32) bok_guid FK
        TEXT kundenummer
        TEXT navn
        TEXT organisasjonsnr
        TEXT adresse
        TEXT epost
        CHAR(32) valuta_guid FK
        CHAR(32) betalingsbetingelse_guid FK
        CHAR(32) mva_kode_guid FK
        INTEGER aktiv
    }

    LEVERANDORER {
        CHAR(32) guid PK
        CHAR(32) bok_guid FK
        TEXT leverandornummer
        TEXT navn
        TEXT organisasjonsnr
        TEXT adresse
        TEXT epost
        CHAR(32) valuta_guid FK
        CHAR(32) betalingsbetingelse_guid FK
        INTEGER aktiv
    }

    FAKTURAER {
        CHAR(32) guid PK
        CHAR(32) bok_guid FK
        TEXT fakturanummer
        TEXT type
        CHAR(32) kunde_guid FK
        CHAR(32) leverandor_guid FK
        CHAR(32) valuta_guid FK
        DATE fakturadato
        DATE forfallsdato
        TIMESTAMP posteringsdato
        TEXT status
        CHAR(32) betalingsbetingelse_guid FK
        CHAR(32) transaksjon_guid FK
    }

    FAKTURALINJER {
        CHAR(32) guid PK
        CHAR(32) faktura_guid FK
        TEXT beskrivelse
        BIGINT antall_teller
        BIGINT antall_nevner
        BIGINT enhetspris_teller
        BIGINT enhetspris_nevner
        CHAR(32) inntekt_konto_guid FK
        CHAR(32) kostnad_konto_guid FK
        CHAR(32) mva_kode_guid FK
        INTEGER mva_inkludert
        BIGINT rabatt_teller
        BIGINT rabatt_nevner
    }

    BETALINGSBETINGELSER {
        CHAR(32) guid PK
        TEXT navn
        TEXT type
        INTEGER forfallsdager
        INTEGER kontantrabatt_dager
        BIGINT rabatt_teller
        BIGINT rabatt_nevner
    }

    BOKER ||--o{ KONTOER : har
    KONTOER ||--o| BOKER : er_rotkonto_for
    BOKER ||--o{ REGNSKAPSPERIODER : har
    BOKER ||--o{ TRANSAKSJONER : inneholder

    KONTOKLASSER ||--o{ KONTOER : klassifiserer

    KONTOER ||--o{ KONTOER : overordnet_for
    KONTOER ||--o{ POSTERINGER : brukes_i

    VALUTAER ||--o{ KONTOER : brukes_av
    VALUTAER ||--o{ TRANSAKSJONER : brukes_i
    VALUTAER ||--o{ VALUTAKURSER : fra_valuta
    VALUTAER ||--o{ VALUTAKURSER : til_valuta

    REGNSKAPSPERIODER ||--o{ TRANSAKSJONER : gjelder_for

    TRANSAKSJONER ||--o{ POSTERINGER : inneholder
    TRANSAKSJONER ||--o{ MVA_LINJER : har

    MVA_KODER ||--o{ MVA_LINJER : brukes_i
    MVA_KODER ||--o{ KONTOER : brukes_av
    KONTOER ||--o{ MVA_KODER : posteres_pa

     KONTOER ||--o{ LOT : spores_i
    BOKER ||--o{ BUDSJETTER : har
    BUDSJETTER ||--o{ BUDSJETTLINJER : inneholder
    KONTOER ||--o{ BUDSJETTLINJER : budsjetteres_pa

    BOKER ||--o{ PLANLAGTE_TRANSAKSJONER : har

    BOKER ||--o{ KUNDER : har
    BOKER ||--o{ LEVERANDORER : har
    BOKER ||--o{ FAKTURAER : har

    VALUTAER ||--o{ KUNDER : bruker
    VALUTAER ||--o{ LEVERANDORER : bruker
    VALUTAER ||--o{ FAKTURAER : bruker

    BETALINGSBETINGELSER ||--o{ KUNDER : brukes_av
    BETALINGSBETINGELSER ||--o{ LEVERANDORER : brukes_av
    BETALINGSBETINGELSER ||--o{ FAKTURAER : brukes_i

    MVA_KODER ||--o{ KUNDER : standard_for
    MVA_KODER ||--o{ FAKTURALINJER : brukes_i

    KUNDER ||--o{ FAKTURAER : mottar
    LEVERANDORER ||--o{ FAKTURAER : sender

    FAKTURAER ||--o{ FAKTURALINJER : inneholder
    TRANSAKSJONER ||--o| FAKTURAER : kobles_til

    KONTOER ||--o{ FAKTURALINJER : inntektskonto_for
    KONTOER ||--o{ FAKTURALINJER : kostnadskonto_for

```

1.7 SQL-implementasjon

Datamodellen ble implementert i PostgreSQL ved hjelp av et SQL-skript (oppgave1.sql). 
Her definerte vi alle tabellene med riktige datatyper, primærnøkler og fremmednøkler i henhold til diagrammet. Noen av attributtene i oppgaveteksten ble beskrevet som boolsk flag. I implementasjon valgte vi å bruke BOOLEAN-datatype, da dette gir bedre lesbarhet. Verdien 0 og 1 fra diagramet tilsvarer henholdsvis FALSE og TRUE i databasen.

1.8 3NF / normalform

Datamodellen er normalisert til tredje normalform (3NF).

Først oppfyller modellen første normalform (1NF), siden alle tabellere inneholder atomiske vardier, og det ikke finnes gjentakende grupper eller multiverdifelter. Fir eksempel, legres valutainformasjon, kontoinformasjon og kundeinformasjon i egne tabeller, og hver kolonne inneholder én verdi av én type.

Videre oppfyller modellen andre normalform (2NF), siden alle tabellene har enkle primærnøkler (guid). Dette innebærer at alle ikke-nøkkelattributter er fullt funksjonelt avhengige av hele primærnøkkelen. Det finnes ingen sammensatte primærnøkler, og dermed heller ingen delvise avhengigheter. 

Til slutt oppfyller modellen tredje normalform (3NF), fordi det finnes ingen avhengigheter mellom ikke-nøkkelattributter. Opplysninger som kan gjenbrukes flere steder, er skilt ut i egne tabeller. For eksempel, er valutadata samlet i valutaer, MVA- data i mva_koder, ogsv. Tabeller som kunder, leverandører, fakturaer, kontoer og fakturalinjer refererer til disse via fremmednøkler i stedet for å lagrede samme opplysningene flere ganger. 
Dette reduserer redundans og bidrar til bedre dataintegreritet i databasen. 

---

## Oppgave 5: Ytelsesanalyse med `EXPLAIN ANALYZE` og `MATERIALIZED VIEW`

-Del A-
Vi har opprettet viewet v_salgsrapport som henter data fra fem tabeller. Spørringen beregner enhetspris og totalbeløp inkludert MVA ved å konvertere teller/nevner til numeric for å sikre nøyaktighet i beregningene.

```sql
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
```

-Del B-

Vi har kjørt denne spøringen mot database:

```sql
EXPLAIN (ANALYZE, BUFFERS, FORMAT TEXT) SELECT * FROM v_salgsrapport;
```
Resultat fra PostgreSQL:
"Hash Join  (cost=34.95..52.11 rows=70 width=1128) (actual time=0.041..0.045 rows=2 loops=1)"
"  Hash Cond: (f.kunde_guid = k.guid)"
"  Buffers: shared hit=4"
"  ->  Hash Join  (cost=23.60..37.24 rows=70 width=774) (actual time=0.021..0.024 rows=2 loops=1)"
"        Hash Cond: (fl.faktura_guid = f.guid)"
"        Buffers: shared hit=3"
"        ->  Hash Right Join  (cost=11.57..25.02 rows=70 width=692) (actual time=0.012..0.014 rows=2 loops=1)"
"              Hash Cond: (mk.guid = fl.mva_kode_guid)"
"              Buffers: shared hit=2"
"              ->  Seq Scan on mva_koder mk  (cost=0.00..12.00 rows=200 width=148) (actual time=0.002..0.002 rows=2 loops=1)"
"                    Buffers: shared hit=1"
"              ->  Hash  (cost=10.70..10.70 rows=70 width=940) (actual time=0.004..0.005 rows=2 loops=1)"
"                    Buckets: 1024  Batches: 1  Memory Usage: 9kB"
"                    Buffers: shared hit=1"
"                    ->  Seq Scan on fakturalinjer fl  (cost=0.00..10.70 rows=70 width=940) (actual time=0.002..0.002 rows=2 loops=1)"
"                          Buffers: shared hit=1"
"        ->  Hash  (cost=10.90..10.90 rows=90 width=346) (actual time=0.005..0.005 rows=2 loops=1)"
"              Buckets: 1024  Batches: 1  Memory Usage: 9kB"
"              Buffers: shared hit=1"
"              ->  Seq Scan on fakturaer f  (cost=0.00..10.90 rows=90 width=346) (actual time=0.002..0.002 rows=2 loops=1)"
"                    Buffers: shared hit=1"
"  ->  Hash  (cost=10.60..10.60 rows=60 width=550) (actual time=0.012..0.012 rows=2 loops=1)"
"        Buckets: 1024  Batches: 1  Memory Usage: 9kB"
"        Buffers: shared hit=1"
"        ->  Seq Scan on kunder k  (cost=0.00..10.60 rows=60 width=550) (actual time=0.008..0.008 rows=2 loops=1)"
"              Buffers: shared hit=1"
"Planning:"
"  Buffers: shared hit=316"
"Planning Time: 5.003 ms"
"Execution Time: 0.134 ms"

Konkluderer vi at PostgreSQL valgte `Hash Join`. Dette er effektiv for å koble sammen tabeller ved å lage en midlertidig hashtabell og indekser i minnet for å raskt matche rader.

Estimert cost er fra 52.11 (indirekt kostnaden som brukes av systemet)
Faktisk kjøretid er ca 0.134 ms (tiden faktisk er, basert på testkjøringen)

Den operasjonen som tar lengst tid er Hash Right Join (actual time = 0.014 ms). Dette er fordi denne operasjonen må vente at underliggende tabell (Seq Scan) og Heshtabell blir bygget i minnet før den kan utføre selve koblingen av dataene.

-Del C-

Vi opprettet MATERIALIZED VIEW for å samnnligne den med en kjøretid i del B:

```sql
CREATE MATERIALIZED VIEW mv_salgsrapport AS
SELECT * FROM v_salgsrapport;
```

Og kjørt SQL-spørringen til dette view-et:

```sql
EXPLAIN ANALYZE SELECT * FROM mv_salgsrapport ;
```

Faktisk kjøretid var ca 0.033 ms (tiden faktisk er, basert på testkjøringen) (x4 raskere enn å hente ut data ved å kjøre EXPLAIN SELECT.)

Så konkluderer vi at det å opprette MATERIALIZED VIEW funker mye bedre for å finne data ut vi trenger å bruke oftere i framtiden.

-Del D-

Materialiserte viewet raskere for lesing fordi det er viewet som ligger fysisk lagret på disken som en tabell. Vanlig viewet blir kjørt bare når spørringen blir kjørt frem til systemet som krever mange ressurser av CPU, fordi systemet regner ut alle JOIN-er. 
Det er mye raskere å bruke materialisert typen, men den største ulempen er datakonsistens fordi denne typen av viewet bruker "snapshot" - øyeblikksbilde av data slik de var da viewet ble opprettet eller oppdatert.

For å unngå denne ulempen, kan vi bruke kommandoen `REFRESH MATERIALIZED VIEW`, som oppdaterer det materialisert viewet manuelt. Dette garanterer at snapshot inneholder ferske data slik de eksisterer det gitte tidspunktet.

I dette tilfelle når man trenger å lagre terrabyte med inforamsjon, det kan bli svært kostbart for systemressursene. Dette gjelder også når det er nødvendig å vise data som oppdateres hvert minutt, og systemet krever nøyaktig informasjon eller tall i sanntid (dynamisk oppdatert data), fordi da må vi refreshe denne typen av viewet hver eget minutt eller sekund.

---

## Oppgave 6: Databaseadministrasjon og Tilgangskontroll

I denne oppgaven implementerer vi tilgangskontroll i databasen ved å opprette roller og brukere, tildele rettigheter og bruke Row Level Security (RLS) for å begrense tilgang til data på radnivå.

Del A: Roller og Bruker.

En rolle er et sikkerhetsobjekt som brukes til å gruppere retigheter. I systemet vårt har vi 4 roller, som representerer ulike tilgangsnivåer: 
- regnskap_admin - skal ha full tilgang (SELECT, INSERT, UPDATE, DELETE ) til alle tabeller og kan administrere databasen;
- revisor - skal kun ha lesetilgang (SELECT) til alle tabeller;
- regnskapsforer - skal ha lesetilgang til alle tabeller, samt rettigheter til å sette inn og oppdatere transaksjonsdata (transaksjoner, posteringer, MVA-injer); skal ikke kunne slette data;
- les_tilgang - rolle som kun ha lesetilgang (SELECT) på tabbele: kontoer, kontoklasser og valutaer;

I tillegg til rollene, har vi fire brukere (USERS). Bruker i DBMS er en rolle som har lov til å logge inn. 

Del B: Rettigheter.

I denne delen tildelte vi først nødvendige rettigheter til hver rolle ved hjelp av GRANT-commandoen, og deretter ble rollene tilordnet til de respektive brukerne. Vi tok utgangspunkt i prinsippet om minste rettighet (Principle of Least Privilege), som innebærer at brukere, systemer, programmer og prosesser kun gis de tilgangene og privilegiene som er nødvendige for å utføre sine legitime oppgaver. For eksempel fikk regnskapsføreren lesetilgang til alle tabeller, samt mulighet til å sette inn og oppdatere transaksjonsdata, men uten rettigheter til å utføre DELETE-operasjoner.

Del C: Verifisering og testing. 


For å verifisere tilgangskontrollen ble det først kjørt en sporring mot information_schema.role_table_grants for å kontrollere hvilke rettigheter som var tildelt hver rolle.

Derreter ble tilgangene testet i praksis ved bruk av SET ROLE, som gjør det mulig å simulere hvordan systemet oppfører seg for ulike brukere.

Testene viste at:
- bokforer_per ikke kan slette fra transaksjoner (ERROR:  permission denied for table transaksjoner)
- ekstern_revisor ikke kan lese fra transaksjoner (ERROR:  permission denied for table transaksjoner)
- ekstern_revisor kan lese fra kontoer, siden SELECT-spørringen ble utført uten feil

Del D: Row Level Security (RLS).

I denne delen aktiverte vi Row Level Security (RLS) på tabellen transaksjoner for å kontrollere hvilke rader ulike roller kan lese.

Det ble opprette en policy for rollen regnskapsforer som begrenser tilgangen til kun transaksjoner fra nåværende år, basert på bilagsdato. Dette sikrer at brukeren ikke kan se historiske data fra tidliere år.

For rollen revisor ble det opprettet en egen policy med USING (true), som gir tilgang til alle råder i tabellen.

For å kunne teste RLS-policy ble det midlertidig lagt inn testdata som inkluderte transaksjoner fra et tidligere år (2025).

Testene ble gjennomført ved hjelp av SET ROLLE og viste at regnskapsforer kun kunne se transaksjoner fra 2026, mens revisor hadde tilgang til både 2025- og 2026-transaksjonene. 


Del E: Diskusjon.

ROLE i PostgreSQL er en samling av rettigheter. USER og ROLE er egentlig det samme fordi begge to er roller. Forskjellen er at USER er en rolle som har rett til å logge inn. 

Det å tildele rettigheter til roller i stedet for direkte til brukere er god praksis fordig det gjør systemet mer oversiktlig og lettere å vedlikeholde. Hvis vi trenger å gjøre endringer, kan vi gjøre det ett sted, i stedet for å måtte oppdatere alle brukere individuelt.

GRANT styrer tilgang på tabellnivå (helle tabellen), mens Row Level Security gjør
det mulig å begrense hvilke rader en bruker kan se. 
I systemet vårt med GRANT ka en regnskapsforer få tilgang til tabellen transaksjoner, men uten RLS kan de se alle transaksjoner. Med RLS kan vi begrense slik at regnskapsfører kun se transaksjoner fra innevørende år, mens revisor fortsatt kan se alle transaksjoner.

---

## Oppgave 7: Atomisk Regnskapspostering (K10.1, K10.2)

Hvis systemet krasjer mellom disse to radene uten transaksjonsbehandling, vil operasjonen bli kun delvis utført. Det betyr at atomisiteten i operasjonen som ble krasjet blir ødelagt, og vi kunne finne ut en feil informasjon om posteringer som er uønskelig i systemet, fordi da må vi slette feil data manuell. Dette fører frem til inkonsistens i regnskapet, mer presist vil hovedboken angi bilagsnummeret mens balansen og resultat ikke ville stemme overens.

Det er nettopp A som står for Atomicity. Dette er fordi prinsippet av dobbelt bokholderi krever at summen av debet og kredit må være balansert alltid. Vi kan ikke rett og slett behandle pengene som sendes "halvveis", fordi da blir det ubalanserte data, feil informasjon, og penger som forsvinner eller oppstår fra intet for brukeren. Reglen "Alt ellet ingenting" passer et system med spesiell krav, der det er avgjørende å behandle data mellom flere tabeller som én logisk enhet.

---

## Oppgave 8: Feilhåndtering og Gjenoppbygging (K10.3, K10.4, K10.5, K10.6)

-Teoretisk del A-

-1-

Transaksjonen med nummeret 1 skal REDO-es etter krasjet fordi denne transkajonen ble lagret av "COMMIT" før krasjet skjedde. Det betyr denne transaksjonen vil bli lagret, og "guid" blir fortsatt "A1". Det kunne vi se over linje 7 der lagrer vi data i T1, mens programmen krasjer i linje 9. Siden "COMMIT" i transaksjoner garanterer Atomicity, data lagres frem etter denne komandoen.
T2 vil UNDO-es, fordi dette er endringene som ble gjørt i linje 4 og 8, men krasjet som skjedde i linje 9. Siden var det før det kom noen "COMMIT", transaksjonen ble ikke fullført, og DBHS må derfor fjerne alle spor etter T2 for å bringe databasen tilbake til konsinent tilstand. Det betyr Atomicity at ingen av endringene til T2 skal bli stående.

-2-

Rollen til sjekkpunktet i linje 5 er å fungere som et punkt der det synkroniseres og garanteres at alle endringer gjort frem til dette tidspunktet er skrevet ned på lagringsdisken. Denne prosessen skjer mellom RAM og selve disken. Det viktigste med dette sjekkpunktet er at databasen slipper å skanne hele transaksjonsloggen for å finne data som ikke er bekreftet lagret, med "CHECKPOINT" sparer vi mye ressurser, da gjenopprettingen blir mer effektiv.

-3-

En instansfeil innebærer feil når data som ble lagret i RAM-minne er tapt, mens har vi mulighet å lagre logs i lagringsdisken. God eksempel er strømbrudd som slår av systemet vårt. Når vi slår dette på, har vi muligheten til å lese loggene som ble lagret på disken og gjennoprette en konsistent tilstand ved hjelp av "UNDO" og "REDO".

En mediefeil er mer kritisk. Dette skjer når selve lagringsdisken svikter fysisk (diskkrasj). I dette tilfellet er både selve databasen og transaksjonsloggen ofte tapt, fordi de lå på mediet som ble ødelagt. Her kan ikke systemet rydde opp selv ved hjelp av logger.

Rollen til sikkerhetskopiering (backup) er helt avgjørende fordi det er den eneste måten å håndtere mediefeil på. Sikkerhetskopiering gir oss muligheten til å gjenopprette data til en tilstand der vi vet at alt var i orden. Ved å lagre sikkerhetskopien på et annet fysisk sted, sikrer vi at vi ikke mister data selv om serveren for eksempel skulle brenne opp eller bli totalødelagt.

-Praktisk del B-

```sql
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
```

---

## Oppgave 10: Sanntids Valutakurs-Cache med Redis

Vi implementerte demo-scriptet, som viser hvordan Redis-caching funker i praksis, også utførte det for å få dette resultatet:

=================================================================
  OPPGAVE 10A: Valutakurs-Cache med Redis
  NS 4102 Regnskapssystem
=================================================================

[1] Initialiserer PostgreSQL-skjema...
11:36:05 [INFO] Skjema initialisert og grunnvalutaer lagt til
    Skjema klart ✓

[2] Tømmer Redis-cache for å starte rent...
11:36:05 [INFO] Slettet 9 kursnøkler fra cache
    Slettet 9 nøkler ✓

-----------------------------------------------------------------
  DEMONSTRASJON 1: 10 kall for USD/NOK
-----------------------------------------------------------------
  Kall     Status             Kurs       TTL       Tid
  ----     ------             ----       ---       ---
11:36:05 [INFO] CACHE MISS: USD:NOK — kaller eksternt API
11:36:05 [INFO] API-kurs hentet: USD/NOK = 9.335156 (40ms)
11:36:05 [INFO] CACHE SET: USD:NOK = 9.335156 (TTL: 3600s)
11:36:05 [INFO] Kurs lagret atomisk: USD/NOK = 9.335156
11:36:05 [INFO] PostgreSQL oppdatert atomisk: USD:NOK = 9.335156
     1   CACHE MISS     9.3352 NOK     3600s      48ms
11:36:05 [INFO] CACHE HIT: USD:NOK = 9.335156 (TTL: 3600s)
     2   CACHE HIT      9.3352 NOK     3600s       5ms
11:36:05 [INFO] CACHE HIT: USD:NOK = 9.335156 (TTL: 3600s)
     3   CACHE HIT      9.3352 NOK     3600s       9ms
11:36:05 [INFO] CACHE HIT: USD:NOK = 9.335156 (TTL: 3600s)
     4   CACHE HIT      9.3352 NOK     3600s      11ms
11:36:06 [INFO] CACHE HIT: USD:NOK = 9.335156 (TTL: 3600s)
     5   CACHE HIT      9.3352 NOK     3600s      10ms
11:36:06 [INFO] CACHE HIT: USD:NOK = 9.335156 (TTL: 3599s)
     6   CACHE HIT      9.3352 NOK     3599s      10ms
11:36:06 [INFO] CACHE HIT: USD:NOK = 9.335156 (TTL: 3599s)
     7   CACHE HIT      9.3352 NOK     3599s      11ms
11:36:06 [INFO] CACHE HIT: USD:NOK = 9.335156 (TTL: 3599s)
     8   CACHE HIT      9.3352 NOK     3599s       9ms
11:36:06 [INFO] CACHE HIT: USD:NOK = 9.335156 (TTL: 3599s)
     9   CACHE HIT      9.3352 NOK     3599s       9ms
11:36:06 [INFO] CACHE HIT: USD:NOK = 9.335156 (TTL: 3599s)
    10   CACHE HIT      9.3352 NOK     3599s      10ms

-----------------------------------------------------------------
  DEMONSTRASJON 2: 5 kall for EUR/NOK (nytt valutapar)
-----------------------------------------------------------------
  Kall     Status             Kurs       TTL
  ----     ------             ----       ---
11:36:06 [INFO] CACHE MISS: EUR:NOK — kaller eksternt API
11:36:06 [INFO] API-kurs hentet: EUR/NOK = 10.967635 (51ms)
11:36:06 [INFO] CACHE SET: EUR:NOK = 10.967635 (TTL: 3600s)
11:36:06 [INFO] Kurs lagret atomisk: EUR/NOK = 10.967635
11:36:06 [INFO] PostgreSQL oppdatert atomisk: EUR:NOK = 10.967635
     1   CACHE MISS    10.9676 NOK     3600s
11:36:06 [INFO] CACHE HIT: EUR:NOK = 10.967635 (TTL: 3600s)
     2   CACHE HIT     10.9676 NOK     3600s
11:36:07 [INFO] CACHE HIT: EUR:NOK = 10.967635 (TTL: 3600s)
     3   CACHE HIT     10.9676 NOK     3600s
11:36:07 [INFO] CACHE HIT: EUR:NOK = 10.967635 (TTL: 3600s)
     4   CACHE HIT     10.9676 NOK     3600s
11:36:07 [INFO] CACHE HIT: EUR:NOK = 10.967635 (TTL: 3600s)
     5   CACHE HIT     10.9676 NOK     3600s

-----------------------------------------------------------------
  DEMONSTRASJON 3: Tving API-kall (tvungen_oppdatering=True)
-----------------------------------------------------------------
11:36:07 [INFO] CACHE HIT: USD:NOK = 9.335156 (TTL: 3598s)
  Kurs FØR tvungen oppdatering: 9.335156
11:36:07 [INFO] CACHE MISS: USD:NOK — kaller eksternt API
11:36:07 [INFO] API-kurs hentet: USD/NOK = 9.335156 (44ms)
11:36:07 [INFO] CACHE SET: USD:NOK = 9.335156 (TTL: 3600s)
11:36:07 [INFO] Kurs lagret atomisk: USD/NOK = 9.335156
11:36:07 [INFO] PostgreSQL oppdatert atomisk: USD:NOK = 9.335156
  Kurs ETTER tvungen oppdatering: 9.335156
  (Ny TTL satt til 3600s)

-----------------------------------------------------------------
  REDIS-STATUS
-----------------------------------------------------------------
  Versjon:          7.4.8
  Brukt minne:      1.13 MB
  Antall nøkler:    2
  Cache-nøkler:     2

-----------------------------------------------------------------
  CACHE-STATISTIKK (fra PostgreSQL Kurslogg)
-----------------------------------------------------------------
  Totale kall:      26
  Cache Hits:       14
  Cache Misses:     12
  Hit-rate:         53.8%

=================================================================
  Demonstrasjon fullført!
=================================================================

Først ble PostgreSQL-schemaet initialisert, og Redis cachen tømt for å sikre en ren start.

I demonstrasjon 1 ble det utført 10 kall for valutaparet USD/NOK. Vi fikk CACHE MISS i det første kallet, siden kurset ikke var lagret i Redis. Systemet hentet derfor kursen fra et eksternt API, lagret i Redis med TTL 3600 sekunder og lagret i PostgreSQL. De påfølgene kallene resulterte i CACHE HIT, siden kursen allerede var lagret i Redis.

I demonstrasjon 2 ble det utført 5 kall for et nytt valutapar (EUR/NOK). Her ser vi samme mønster: først kall gir CACHE MISS og resten - CACHE HIT.

I demonstrasjon 3 ble det brukt tvungen oppdatering (tvungen_oppdatering = True). Dette tvunger systemet til å ignorere cachen og hente ny kurs fra eksternt API.
Den nye kursen ble lagret i Redis og PostgreSQL, og "time to live" ble satt på nytt.

Resultatet viser oss, at REDIS brukte 1.13 mb av system-minne, for å lagre CACHE-HIT, som innebærer at systemet bruker en data om kurser i RAM, som mye raskere enn å sende spørringer frem til API-en for å hente den. Vi finner ut stor forskjellen mellom CAHCE-MISS(40ms) og CACHE-HIT(5ms) som er ca. 8x raskere. En hit-rate på 53.8 % er et godt startpunkt for denne demonstrasjonen. 

I et produksjonsmiljø vil denne raten stige betraktelig ettersom antall brukere og hyppigheten av forespørsler øker, ettersom de mest populære valutaparene vil ligge "varme" i cachen nesten hele tiden. I tillegg ser vi at TTL funker her på en riktig måte, fordi cachen automatisk håndterer utløp er essensielt for å sikre at valutakursene ikke blir gamle over tid.

For å undersøke hva som lagres i PostgreSQL, kjørte spørringer mot relevante tabeller i database. 
Vi skrev denne spørringen for å finne ut Kurslogg basert på et tidspunkt frem til PostgreSQL: 

```sql
SELECT * FROM "Kurslogg" ORDER BY tidspunkt DESC LIMIT 20;
```
Og fikk dette resultatet, som viser imformasjon om hver kall, samt tidspunkt og om det var HIT eller MISS:

 id | valutapar |   hendelse   |   kurs    |   kilde   | ttl_sekunder | responstid_ms |           tidspunkt           
----+-----------+--------------+-----------+-----------+--------------+---------------+-------------------------------
 38 | USD:NOK   | CACHE_MISS   |  9.335156 |           |              |            45 | 2026-04-22 11:36:07.415468+00
 37 | USD:NOK   | DB_OPPDATERT |  9.335156 | api_cache |              |               | 2026-04-22 11:36:07.410321+00
 36 | USD:NOK   | CACHE_HIT    |  9.335156 |           |         3598 |               | 2026-04-22 11:36:07.357817+00
 35 | EUR:NOK   | CACHE_HIT    | 10.967635 |           |         3600 |               | 2026-04-22 11:36:07.241148+00
 34 | EUR:NOK   | CACHE_HIT    | 10.967635 |           |         3600 |               | 2026-04-22 11:36:07.129294+00
 33 | EUR:NOK   | CACHE_HIT    | 10.967635 |           |         3600 |               | 2026-04-22 11:36:07.015733+00
 32 | EUR:NOK   | CACHE_HIT    | 10.967635 |           |         3600 |               | 2026-04-22 11:36:06.902351+00
 31 | EUR:NOK   | CACHE_MISS   | 10.967635 |           |              |            52 | 2026-04-22 11:36:06.789081+00
 30 | EUR:NOK   | DB_OPPDATERT | 10.967635 | api_cache |              |               | 2026-04-22 11:36:06.777522+00
 29 | USD:NOK   | CACHE_HIT    |  9.335156 |           |         3599 |               | 2026-04-22 11:36:06.608294+00
 28 | USD:NOK   | CACHE_HIT    |  9.335156 |           |         3599 |               | 2026-04-22 11:36:06.496394+00
 27 | USD:NOK   | CACHE_HIT    |  9.335156 |           |         3599 |               | 2026-04-22 11:36:06.38162+00
 26 | USD:NOK   | CACHE_HIT    |  9.335156 |           |         3599 |               | 2026-04-22 11:36:06.268075+00
 25 | USD:NOK   | CACHE_HIT    |  9.335156 |           |         3599 |               | 2026-04-22 11:36:06.155293+00
 24 | USD:NOK   | CACHE_HIT    |  9.335156 |           |         3600 |               | 2026-04-22 11:36:06.04271+00
 23 | USD:NOK   | CACHE_HIT    |  9.335156 |           |         3600 |               | 2026-04-22 11:36:05.928945+00
 22 | USD:NOK   | CACHE_HIT    |  9.335156 |           |         3600 |               | 2026-04-22 11:36:05.813125+00
 21 | USD:NOK   | CACHE_HIT    |  9.335156 |           |         3600 |               | 2026-04-22 11:36:05.701013+00
 20 | USD:NOK   | CACHE_MISS   |  9.335156 |           |              |            41 | 2026-04-22 11:36:05.59452+00
 19 | USD:NOK   | DB_OPPDATERT |  9.335156 | api_cache |              |               | 2026-04-22 11:36:05.590417+00

For å få et fulstendig bilde av hva som lagres i PosgreSQL, kjørte vi også sporring mot "Valutakurser":

```sql
SELECT 
        fra.kode AS fra,
        til.kode AS til,
        vk.kursdato,
        vk.kurs_teller::numeric/vk.kurs_nevner AS kurs,
        vk.kilde,
        vk.hentet_tid
FROM "Valutakurser" vk
JOIN "Valutaer" fra ON fra.guid = vk.fra_valuta_guid
JOIN  "Valutaer" til ON til.guid = vk.til_valuta_guid
ORDER BY vk.hentet_tid DESC
LIMIT 20;
```
 fra | til |  kursdato  |          kurs          |   kilde   |          hentet_tid           
-----+-----+------------+------------------------+-----------+-------------------------------
 NOK | EUR | 2026-05-02 | 0.09180000000000000000 | api_cache | 2026-05-02 20:03:20.541915+00
 NOK | USD | 2026-05-02 | 0.10760900000000000000 | api_cache | 2026-05-02 20:03:20.494348+00
 JPY | NOK | 2026-05-02 | 0.05918400000000000000 | api_cache | 2026-05-02 20:03:20.441563+00
 CHF | NOK | 2026-05-02 |    11.8784480000000000 | api_cache | 2026-05-02 20:03:20.359656+00
 DKK | NOK | 2026-05-02 |     1.4601820000000000 | api_cache | 2026-05-02 20:03:19.994411+00
 SEK | NOK | 2026-05-02 | 1.00681400000000000000 | api_cache | 2026-05-02 20:03:19.738827+00
 GBP | NOK | 2026-05-02 |    12.6161210000000000 | api_cache | 2026-05-02 20:03:19.41578+00
 EUR | NOK | 2026-05-02 |    10.8932930000000000 | api_cache | 2026-05-02 20:03:19.370322+00
 USD | NOK | 2026-05-02 |     9.2928890000000000 | api_cache | 2026-05-02 20:03:19.301774+00
 NOK | EUR | 2026-05-01 | 0.09178500000000000000 | api_cache | 2026-05-01 22:03:19.893651+00
 NOK | USD | 2026-05-01 | 0.10759600000000000000 | api_cache | 2026-05-01 22:03:19.835685+00
 JPY | NOK | 2026-05-01 | 0.05921800000000000000 | api_cache | 2026-05-01 22:03:19.775731+00
 CHF | NOK | 2026-05-01 |    11.8684740000000000 | api_cache | 2026-05-01 22:03:19.725853+00
 DKK | NOK | 2026-05-01 |     1.4602800000000000 | api_cache | 2026-05-01 22:03:19.668353+00
 SEK | NOK | 2026-05-01 | 1.00406500000000000000 | api_cache | 2026-05-01 22:03:19.602195+00
 GBP | NOK | 2026-05-01 |    12.6061260000000000 | api_cache | 2026-05-01 22:03:19.362845+00
 EUR | NOK | 2026-05-01 |    10.8937800000000000 | api_cache | 2026-05-01 22:03:19.314569+00
 USD | NOK | 2026-05-01 |     9.2917670000000000 | api_cache | 2026-05-01 22:03:19.262947+00
 NOK | EUR | 2026-04-30 | 0.09185100000000000000 | api_cache | 2026-04-30 18:03:19.97555+00
 NOK | USD | 2026-04-30 | 0.10734100000000000000 | api_cache | 2026-04-30 18:03:19.929678+00

Basert på disse spørringene ser vi at PostgreSQL lagrer både loggdata "Kurslogg", som viser hvordan systemet brukes, og faktiske valutakurser som hentes fra API.

Basert på resultatene ser vi at API-caching fungerer som forventet. Bruken av TTL (3600 sekunder) sikrer effektiv cache-håndtering, og data synkroniseres fra Redis til PostgreSQL, noe som forbedrer systemets ytelse ved å unngå unødvendige kall mot et eksternt API, siden påfølgene forespørsel kan besvares direkte fra Redis. Ved "CACHE_MISS" hentes kursen fra et eksternt API, lagres i Redis og etter det in PostgreSQl gjennom en atomisk databaseoperasjon. Ved "CACHE_HIT" returneres vardien direkte fra Redis, og hendelsen logges i "Kurslogg". 

Hvis Redis-cachen inneholder en foreldet valutakurs, kan det føre til unøyaktige kurs-beregning og feilberegning eller tap i det hele tatt. Det kan føre til et tap i det hele tatt, i så fall vil transaksjoner registreres i systemet få feil verdi, f.eks. inneholde verdi fra i går, som er uakseptabelt, fordi man som bruker systemet skal beregne urealisert valutagevinst eller, som sagt, tap.

For å håndtere dette brukes TTL mekanisme (Time To Live), som sørger for at cache-data automatisk fjernes etter en viss tid (3600 sekunder i vårt tilfelle). I tillegg bruker systemet APScheduler (som ligger i Python-script) til å kjøre en periodisk kursoppdatering (det brukes samme interval som for ttl - 3600 sekunder). I eksempel-delen er det agså implementert mulighet for tvungen oppdatering av cache som kan trigges  manuelt via API (ved bruk av "Execute"-knappen i Swagger UI), slik at bruker kan hente ny data fra eksternt API før viktige opoerasjoner.

Dette er et kompromiss mellom høy ytelse (cache) og datanøyaktighet.

Atomisk oppdatering er en veldig viktig del av hvordan systemet fungerer, slik at lagring av valutakurser i PostgreSQL skjer på en konsistent måte. Når en kurs hentes fra et eksternt API, blir den lagret i databasen som én samlet operasjon. Dette sikrer at vi unngår å lagre ufullstendife eller inkonsistente data. Arkitekturen balanserer effektivt behovet for høy ytelse via Redis, og kravet til dataintegritet via PostgreSQL for regnskapsmessige formål.

## Oppgave 11: Staging av Finansielle Dokumenter med MongoDB

Vi implementerte demo-scriptet, som viser hvordan MongoDB-staging funker i praksis, også utførte det for å få dette resultatet:
=================================================================
  OPPGAVE: MongoDB Staging av Finansielle Dokumenter
  NS 4102 Regnskapssystem
=================================================================

───── Steg 1: Initialisering ────────────────────────────────────
[1a] Initialiserer PostgreSQL-skjema...
13:04:33 [INFO] PostgreSQL-skjema initialisert med grunndata
     PostgreSQL ✓
[1b] Initialiserer MongoDB collections...
13:04:33 [INFO] MongoDB-tilkobling: mongodb://mongo_user:mongo_pass@mongo:27...
13:04:33 [INFO] MongoDB collections og indekser initialisert
     MongoDB ✓

───── Steg 2: ETL-pipeline for 3 verdipapirer ───────────────────
  Ticker       Status     Kurser     MongoDB ID                    
  ──────       ──────     ──────     ──────────                    
  AAPL        13:04:33 [INFO] [ETL] Starter pipeline for AAPL
13:04:35 [INFO] EXTRACT: AAPL — 100 handelsdager hentet fra API (1515ms)
13:04:35 [INFO] MongoDB STAGE: AAPL lagret som dokument 69e8c763a41145f498e4c627
13:04:35 [INFO] TRANSFORM: 20 kurser transformert
13:04:35 [INFO] PostgreSQL: 20 kurser lastet for AAPL
13:04:35 [INFO] MongoDB: Dokument 69e8c763a41145f498e4c627 markert som LASTET (20 kurser)
13:04:35 [INFO] [ETL] AAPL: Fullført — 20 kurser lastet (mongo_id=69e8c763a41145f498e4c627)
 OK         20         69e8c763a41145f498e4c627      
  MSFT        13:04:48 [INFO] [ETL] Starter pipeline for MSFT
13:04:48 [INFO] EXTRACT: MSFT — 100 handelsdager hentet fra API (349ms)
13:04:48 [INFO] MongoDB STAGE: MSFT lagret som dokument 69e8c770a41145f498e4c628
13:04:48 [INFO] TRANSFORM: 20 kurser transformert
13:04:48 [INFO] PostgreSQL: 20 kurser lastet for MSFT
13:04:48 [INFO] MongoDB: Dokument 69e8c770a41145f498e4c628 markert som LASTET (20 kurser)
13:04:48 [INFO] [ETL] MSFT: Fullført — 20 kurser lastet (mongo_id=69e8c770a41145f498e4c628)
 OK         20         69e8c770a41145f498e4c628      
  EQNR.OL     13:05:01 [INFO] [ETL] Starter pipeline for EQNR.OL
13:05:02 [WARNING] Ingen kursdata i svar for EQNR.OL: []
13:05:02 [INFO] MongoDB STAGE: EQNR.OL lagret som dokument 69e8c77ea41145f498e4c629
13:05:02 [INFO] TRANSFORM: 20 kurser transformert
13:05:02 [INFO] PostgreSQL: 20 kurser lastet for EQNR.OL
13:05:02 [INFO] MongoDB: Dokument 69e8c77ea41145f498e4c629 markert som LASTET (20 kurser)
13:05:02 [INFO] [ETL] EQNR.OL: Fullført — 20 kurser lastet (mongo_id=69e8c77ea41145f498e4c629)
 OK         20         69e8c77ea41145f498e4c629      

───── Steg 3: MongoDB staging-dokumenter ────────────────────────

  Ticker:        AAPL
  MongoDB _id:   69e8c763a41145f498e4c627
  Hentet:        2026-04-22T13:04:35.438379+00:00
  API-kilde:     alpha_vantage
  ETL-status:    LASTET
  Antall kurser: 20

  Ticker:        MSFT
  MongoDB _id:   69e8c770a41145f498e4c628
  Hentet:        2026-04-22T13:04:48.830458+00:00
  API-kilde:     alpha_vantage
  ETL-status:    LASTET
  Antall kurser: 20

  Ticker:        EQNR.OL
  MongoDB _id:   69e8c77ea41145f498e4c629
  Hentet:        2026-04-22T13:05:02.371498+00:00
  API-kilde:     alpha_vantage
  ETL-status:    LASTET
  Antall kurser: 20

───── Steg 4: PostgreSQL-kurser (siste 5 handelsdager) ──────────

  AAPL:
  Dato         Slutt      Åpning     Høy        Lav        Volum          
  ────         ─────      ──────     ───        ───        ─────          
  2026-04-21   266.1700   271.5000   272.8000   265.4000   50209755       
  2026-04-20   273.0500   270.3300   274.2750   270.2900   36590169       
  2026-04-17   270.2300   266.9600   272.3000   266.7200   61436228       
  2026-04-16   263.4000   266.8000   267.1600   261.2700   43323112       
  2026-04-15   266.4300   258.1600   266.5600   257.8100   49913510       

  MSFT:
  Dato         Slutt      Åpning     Høy        Lav        Volum          
  ────         ─────      ──────     ───        ───        ─────          
  2026-04-21   424.1600   420.2400   427.1800   417.2000   32048495       
  2026-04-20   418.0700   421.1450   423.3300   416.3000   27582237       
  2026-04-17   422.7900   424.8200   431.5800   420.6900   48568190       
  2026-04-16   420.2600   419.8600   420.8200   412.1400   41642361       
  2026-04-15   411.2200   398.0000   414.3699   396.7300   45063389       

  EQNR.OL:
  Dato         Slutt      Åpning     Høy        Lav        Volum          
  ────         ─────      ──────     ───        ───        ─────          
  2026-04-22   271.3000   268.5000   275.2300   266.9400   7042888        
  2026-04-21   275.5100   271.3000   278.1900   270.9200   15992443       
  2026-04-20   275.4600   275.5100   278.0100   275.0800   10816208       
  2026-04-17   271.5600   275.4600   277.0200   268.9900   45252862       
  2026-04-16   267.2200   271.5600   273.9500   264.6200   17992269       

───── Steg 5: Re-prosessering fra MongoDB ───────────────────────
  Scenario: Anta at PostgreSQL-lasting feilet for AAPL.
  Vi kan re-prosessere fra MongoDB uten nytt API-kall.

  Ubehandlede dokumenter i MongoDB: 1
    - AAPL (2026-04-22T13:04:35)

  (I produksjon: kjør re-prosessering fra /staging/ubehandlet)

───── Steg 6: Statistikk ────────────────────────────────────────

  MongoDB staging-statistikk:
  Ticker       Totalt     Staged     Lastet    
  ──────       ──────     ──────     ──────    
  AAPL         1          0          1         
  EQNR.OL      1          0          1         
  MSFT         1          0          1         

  PostgreSQL ETL-logg-statistikk:
  Ticker       OK       Feil     Totalt lastet   Siste kjøring
  ──────       ──       ────     ─────────────   ─────────────
  AAPL         1        0        20              2026-04-22 13:04:35
  EQNR.OL      1        0        20              2026-04-22 13:05:02
  MSFT         1        0        20              2026-04-22 13:04:48

=================================================================
  Demonstrasjon fullført!
=================================================================

Hoved-fordeler ved å beholde rådata i MongoDB er at vi slipper å sende nye API-spørringer hver gang vi skal jobbe med data. I stedet henter vi data fra MongoDB og prosesserer i scriptet. På denne måten kan vi jobbe med informasjonen vi trenger og sende den videre til PostgreSQL.

API-kvoter er en streng begrensning fra tjenester som Alpha Vantage, men ved å bruke MongoDB som staging kan vi teste og utvikle scriptet mange ganger uten å bli blokkert. Det er også raskere å jobbe mot en lokal MongoDB enn å sende HTTP-forespørsler hver gang.
En annen stor fordel er feilhåndtering fordi hvis vi oppdager feil i hvordan dataene er lagret i PostgreSQL, kan vi slette feil data, rette koden, og kjøre prosesseringen på nytt fra MongoDB. Dette gjør det enkelt å reprosessere data flere ganger til resultatet blir riktig, uten å hente data på nytt fra API-et.

Det er også nyttig for feilsøking. Siden rådataene er lagret slik de kom fra API-et, kan vi alltid gå tilbake og sjekke hva som egentlig ble hentet. Da blir det lettere å finne ut hvor feilen har oppstått.
I tillegg gir dette bedre historikk og sporbarhet. Vi kan se hvordan dataene så ut opprinnelig, sammenligne med det som er lagret i PostgreSQL, og forstå hvordan de har blitt behandlet. Dette gjør systemet mer pålitelig og lettere å jobbe med den videre.

---

## Oppgave 12: Refleksjon i forhold til læringsutbytte

Gjennom dette prosjektet har vi arbeidet praktisk med sentrale temaer av dette kurset. Prosjekten har git oss en forståelse av hvordan databaser designes, implementeres, brukes og administreres i praksis. Vi har jobbet med modellering, SQL-utvikling, transaksjonsbehandling, ytelseanalyse, tilgangskontroll, samtidighetskontroll. I tilleg har vi sett i praksis hvordan en relasjondatabase kan kombineres med andre databaseteknologier, som Redis og MongoDB.

Prosjektet tok i utgangspunkt i regnskapsmodellen til GnuCash, noe som gjorde oppgavene spesielt relevante for å forstå dataintegritet, sporbarhet og sikker lagring av finansielle data. Vi har jobbet både med strukturering av data gjennom ER-modellering, og med praktisk implementasjon i PostgreSQL ved hjelp av SQL-script, views, materialized views, transaksjoner, roller og rettigheter. Videre har prosjektet vist hvordan prinsipper som atomisitet og samtidighetskontroll påvirker hvordan systemet fungerer i praksis. 

Samlet sett har prosjektet gitt et godt grunnlag for læringsutbyttene i emnet. Det viste også at databaser ikke bare handler om lagring, men om å lage systemer som er stabile, sikre og konsistente.

## Natalya Maltseva

Dette prosjektet har gitt meg et godt læringsutbytte i forhold til læringsmålene i DATA1500. Jeg opplever at prosjektet har hjulpet meg å se sammenhengen mellom teori og implementasjon, spesielt innen modellering, SQL, transaksjoner og dokumentasjon. 

I starten opplevde jeg prosjektet som gangske utfordrende, siden det var krevende å kombinere forståelse om dobbelt bokholderi med databasebegreper, og det tok tid til jeg så helheten. Etter hvert som jeg jobbet meg gjennom oppgavene, ble sammenhengen tydligere, og jeg fikk bedre forståelse av hvordan databasedesign støtter korrekt håndtering av finansielle data. 

Jeg har lært om transaksjoner og hvordan de utføres i praksis. Gjennom oppgavene om atomisk regnskapspostering, DO-blokker, BEGIN, COMMIT og ROLLBACK fikk jeg erfare hvordan en database kan sikre at enten alle endringener skjer, eller ingen. Dette gjorde begrepene atomisitet og konsistens mye mer konkrete for meg. Jeg fikk også innsikt i feilhåndtering, og i hvordan rollback brukes for å angre endringer dersom noe går galt. 


Videre har prosjekt gitt meg bedre forståelse av samtidighetsproblemer og hvordan låsing, som SELECT FOR UPDATE, kan forhindre feil, og hvordan en INSERT-basert modell kan unngå slike problemer gjennom design. I tilleg her jeg fått erfaring med databaseadministrasjon og tilgangskontroll. Til slutt var det nyttig å få innsikkt i NoSQL og hvordan ulike databaseteknologien kan kombineres i praksis. Samlet sett har dette gitt meg en mer helhetlig forståelse av databaser og deres anvendelse i reele systemer.

## Eivind Hansen

Dette prosjektet har gitt meg et bra læringsutbytte i DATA1500, fordi jeg føler at jeg nå forstår mye bedre hvordan teori faktisk brukes i praksis, og hvordan SQL og NoSQL databaser fungerer i et system sammen.

En viktig del for meg var et arbeid med både DO $$ ... $$-blokker og testdata. Dette gjorde det enklere å bruke variabler og samle flere operasjoner i én isolert blokk. Det var mye lettere å holde oversikt når vi jobbet med flere INSERT-setninger som henger sammen.
Arbeidet med scenarier der vi skulle registrere transaksjoner og posteringer slik at saldo alltid blir 0, har hjulpet meg å forstå dobbelt bokholderi i praksis, selv om har ikke jobbet med dette før. Det ga fint forståelse av hvordan databasen må sikre at debet og kredit balanserer, og hvordan henges det sammen. Det var også nyttig å skrive SQL-spørringer som kontrollerer at transaksjonene faktisk er balansert.

Videre har jeg fått en bedre forståelse av strukturen i kontoplanen gjennom arbeid med opprettelse av kontoer. Jeg har fått innsikt i hvordan hierarki fungerer, med en rotkonto som var overst, kontoklasser som "placeholders", og de faktiske kontoene som tar deltakelse i transaksjoner under. Dette ga meg en mye bedre forståelse for hvordan brukes relasjoner til å bygge opp slike strukturer.
Oppgave 7 og 8 lærte meg hvordan bruk av BEGIN, COMMIT og ROLLBACK er avgjørende for å sikre dataintegritet og unngå inkonsistente tilstander i databasen. I tillegg, fikk jeg også bedre forståelse av feilhåndtering og hvordan databasen kan gjenopprettes med UNDO og REDO.

Jeg har fått innsikt i ytelse gjennom arbeid med EXPLAIN ANALYZE og MATERIALIZED VIEW som gjorde det tydelig at det ikke holder at en spørring er riktig, den må være effektiv.

Arbeidet med Redis og MongoDB har gitt meg en bedre forståelse av hvordan ulike databaseteknologier kan brukes sammen. Med Redis lærte jeg ikke bare hvordan caching kan redusere antall kall til eksterne API-er og gjøre systemet raskere, men også at det kan oppstå problemer hvis data i cache ikke er oppdatert. Dette gjorde det tydelig hvor viktig det er med mekanismer som TTL og kontrollert oppdatering.

MongoDB ga innsikt i hvordan rå data kunne lagres i et fleksibelt format og brukes senere uten å hente alt fra API på nytt. Dette bidro til å forstå hvordan dokumentdatabaser kan brukes som et mellomlager, og hvordan data senere kan transformeres og lagres i en relasjonsdatabase.
Erfaringen jeg har fått med SQL, modellering, tilgangskontroll gjør det mye lettere å implementere slike strukturer. Alt i alt har prosjektet gitt meg en bedre forståelse av hvordan flere teknologier kan samarbeide i ett system og gjør det effektiv.

## Myroslav Andriievskyi

Gjennom dette prosjektet har jeg lært mye mer enn bare å skrive enkle SQL-spørringer. Jeg har forstått bedre hvordan en database kan bygges som et helt system, der kontoer, transaksjoner, posteringer, MVA, valuta og perioder henger sammen.

Jeg har også fått bedre forståelse av dobbelt bokholderi. Det ble tydelig hvorfor hver transaksjon må gå i balanse, og hvordan debet og kredit brukes i praksis ved for eksempel fakturering, lønn, MVA og valutaforskjeller.

Jeg så også hvor viktige foreign keys, constraints og tilgangsroller er for å beskytte data og unngå feil.

Alt i alt har prosjektet gitt meg en bedre forståelse av hvordan databaser brukes i realistiske systemer, ikke bare som tabeller, men som en viktig del av en fungerende løsning.