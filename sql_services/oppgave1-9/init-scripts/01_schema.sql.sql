-- Oppgave 1
-- Oppretter databaseskjema for dobbelt bokholderi i PostgreSQL

CREATE TABLE boker (
    guid CHAR(32) PRIMARY KEY,
    navn TEXT NOT NULL,
    organisasjonsnr TEXT,
    adresse TEXT,
    rot_konto_guid CHAR(32),
    regnskapsaar DATE
);

CREATE TABLE valutaer (
    guid CHAR(32) PRIMARY KEY,
    kode TEXT NOT NULL UNIQUE, -- NOK, USD, EUR
    navn TEXT NOT NULL, -- Norske kroner
    desimaler INTEGER NOT NULL DEFAULT 100 CHECK (desimaler > 0), -- for NOK -> 2
    hent_kurs_flag BOOLEAN NOT NULL DEFAULT FALSE,
    kurs_kilde TEXT
);


CREATE TABLE kontoklasser (
    klasse_nr INTEGER PRIMARY KEY CHECK (klasse_nr BETWEEN 1 AND 8),
    navn TEXT NOT NULL UNIQUE,
    type TEXT NOT NULL CHECK (type IN ('BALANSE', 'RESULTAT')),
    normal_saldo TEXT NOT NULL CHECK (normal_saldo IN ('DEBET', 'KREDIT')),
    beskrivelse TEXT
);

CREATE TABLE regnskapsperioder (
    guid CHAR(32) PRIMARY KEY,
    bok_guid CHAR(32) NOT NULL REFERENCES boker (guid) ON DELETE RESTRICT,
    navn TEXT NOT NULL,
    fra_dato DATE NOT NULL,
    til_dato DATE NOT NULL,
    status TEXT NOT NULL DEFAULT 'AAPEN' CHECK (status IN ('AAPEN', 'LUKKET', 'LAAST')),
    CHECK (fra_dato <= til_dato)
);


CREATE TABLE kontoer (
    guid CHAR(32) PRIMARY KEY,
    bok_guid CHAR(32) NOT NULL REFERENCES boker (guid) ON DELETE RESTRICT,
    overordnet_guid CHAR(32) REFERENCES kontoer(guid) ON DELETE RESTRICT,
    valuta_guid  CHAR(32) NOT NULL REFERENCES valutaer (guid) ON DELETE RESTRICT,              
    kontonummer INTEGER UNIQUE CHECK (kontonummer IS NULL OR kontonummer BETWEEN 1000 AND 8999), -- NULL for placeholder/root accounts                    
    kontoklasse INTEGER NOT NULL REFERENCES kontoklasser (klasse_nr) ON DELETE RESTRICT,                     
    gnucash_type TEXT,
    navn TEXT NOT NULL,
    beskrivelse TEXT,
    er_placeholder BOOLEAN NOT NULL DEFAULT FALSE,
    er_skjult BOOLEAN NOT NULL DEFAULT FALSE,
    mva_pliktig BOOLEAN NOT NULL DEFAULT FALSE,
    mva_kode_guid CHAR(32) -- add FK later, when we create mvakoder
);

CREATE TABLE transaksjoner (
    guid CHAR(32) PRIMARY KEY,
    bok_guid CHAR(32) NOT NULL REFERENCES boker(guid) ON DELETE RESTRICT,                       
    valuta_guid CHAR(32) NOT NULL REFERENCES valutaer(guid) ON DELETE RESTRICT,                       
    bilagsnummer TEXT NOT NULL,
    bilagsdato DATE,
    posteringsdato TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    registreringsdato TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    beskrivelse TEXT NOT NULL,
    kilde TEXT NOT NULL DEFAULT 'manuell' CHECK (kilde IN ('manuell', 'import', 'planlagt')),                       
    periode_guid CHAR(32) NOT NULL REFERENCES regnskapsperioder (guid) ON DELETE RESTRICT                      
);

CREATE TABLE posteringer (
    guid CHAR(32) PRIMARY KEY,
    transaksjon_guid CHAR(32) NOT NULL REFERENCES transaksjoner (guid) ON DELETE CASCADE,  -- parent row is deleted → child rows are automatically deleted                    
    konto_guid CHAR(32) NOT NULL REFERENCES kontoer(guid) ON DELETE RESTRICT, -- Block delete if children exist                       
    tekst TEXT,
    handling TEXT,
    avstemmingsstatus TEXT NOT NULL DEFAULT 'n' CHECK (avstemmingsstatus IN ('n', 'c', 'y')), -- n = not reconciled (not checked); c = cleared (seen/pending), y = reconciled (verified)                       
    avstemmingsdato DATE,
    belop_teller BIGINT NOT NULL,
    belop_nevner BIGINT NOT NULL DEFAULT 100 CHECK (belop_nevner > 0),
    antall_teller BIGINT NOT NULL DEFAULT 0,
    antall_nevner BIGINT NOT NULL DEFAULT 1 CHECK (antall_nevner > 0)
);

CREATE TABLE valutakurser (
    guid CHAR(32) PRIMARY KEY,
    fra_valuta_guid CHAR(32) NOT NULL REFERENCES valutaer (guid) ON DELETE RESTRICT,                    
    til_valuta_guid CHAR(32) NOT NULL REFERENCES valutaer (guid) ON DELETE RESTRICT,                     
    dato TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    kilde TEXT,
    type TEXT CHECK (type IN ('last', 'bid', 'ask', 'nav')), -- last -> latest rate; bid -> bank buys; ask -> bank sells; nav -> valuation
    kurs_teller BIGINT NOT NULL,
    kurs_nevner BIGINT NOT NULL DEFAULT 100 CHECK (kurs_nevner > 0),
    CHECK (fra_valuta_guid <> til_valuta_guid) -- valuta must be different (not NOK to NOK, for ex)
);

CREATE TABLE mva_koder (
    guid CHAR(32) PRIMARY KEY,
    kode TEXT NOT NULL UNIQUE,
    navn TEXT NOT NULL,
    type TEXT NOT NULL CHECK (type IN ('UTGAAENDE', 'INNGAAENDE', 'INGEN')),                    
    sats_teller BIGINT NOT NULL,
    sats_nevner BIGINT NOT NULL DEFAULT 100 CHECK (sats_nevner > 0),
    mva_konto_guid CHAR(32) NOT NULL REFERENCES kontoer (guid) ON DELETE RESTRICT,                     
    aktiv BOOLEAN NOT NULL DEFAULT TRUE -- code that we don't use, but can't delete
);

CREATE TABLE mva_linjer (
    guid CHAR(32) PRIMARY KEY,
    transaksjon_guid CHAR(32) NOT NULL REFERENCES transaksjoner (guid) ON DELETE CASCADE,                       
    mva_kode_guid CHAR(32) NOT NULL REFERENCES mva_koder (guid) ON DELETE RESTRICT,                        
    grunnlag_teller BIGINT NOT NULL,
    grunnlag_nevner BIGINT NOT NULL DEFAULT 100 CHECK (grunnlag_nevner > 0),
    mva_belop_teller BIGINT NOT NULL,
    mva_belop_nevner BIGINT NOT NULL DEFAULT 100 CHECK (mva_belop_nevner > 0)
);

-- After we created KONTOER, we can add FK in BOKER:

ALTER TABLE boker
ADD CONSTRAINT fk_rot_konto
FOREIGN KEY (rot_konto_guid)
REFERENCES kontoer(guid)
ON DELETE RESTRICT;


-- After we created MVAkoder, we can add FK in KONTOER:

ALTER TABLE kontoer
ADD CONSTRAINT fk_mva_kode
FOREIGN KEY (mva_kode_guid)
REFERENCES mva_koder(guid)
ON DELETE RESTRICT;



CREATE INDEX idx_kontoer_bok_guid
    ON kontoer(bok_guid);

CREATE INDEX idx_kontoer_kontonummer
    ON kontoer(kontonummer);

CREATE INDEX idx_kontoer_overordnet_guid
    ON kontoer(overordnet_guid);

CREATE INDEX idx_mva_linjer_transaksjon_guid
    ON mva_linjer(transaksjon_guid);

CREATE INDEX idx_posteringer_konto_guid
    ON posteringer(konto_guid);

CREATE INDEX idx_posteringer_transaksjon_guid
    ON posteringer(transaksjon_guid);

CREATE INDEX idx_transaksjoner_bok_guid
    ON transaksjoner(bok_guid);

CREATE INDEX idx_transaksjoner_periode_guid
    ON transaksjoner(periode_guid);

CREATE INDEX idx_transaksjoner_posteringsdato
    ON transaksjoner (posteringsdato);


COMMENT ON TABLE kontoer
IS 'Hierarkisk kontoplan tilpasset NS 4102.';

COMMENT ON COLUMN kontoer.overordnet_guid
IS 'Selvhenvisende FK som bygger kontohierarkiet.';

COMMENT ON COLUMN kontoer.kontonummer
IS 'Kontonummer i NS 4102, mellom 1000 og 8999.';

COMMENT ON COLUMN kontoer.er_placeholder
IS '1 betyr at kontoen kun er en beholder for underkontoer.';

COMMENT ON COLUMN posteringer.avstemmingsstatus
IS 'n = not reconciled; c = cleared; y = reconciled';

COMMENT ON COLUMN valutakurser.type
IS 'last = latest rate; bid = bank buys; ask = bank sells; nav = valuation';

COMMENT ON TABLE transaksjoner
IS 'Representerer en hendelse in regnskapet som bestar av flere posteringer';

COMMENT ON COLUMN transaksjoner.bilagsdato
IS 'Datoen hendelsen faktisk skjedde';

COMMENT ON COLUMN transaksjoner.posteringsdato
IS 'Datoen transaksjonen ble bokfort i systemet';

COMMENT ON COLUMN transaksjoner.registreringsdato
IS 'Tidspunktet transaksjonen ble registrert i systemet';

COMMENT ON TABLE posteringer
IS 'Detaljerte linjer i en transaksjon som posterer belop mot kontoer (debet/kredit)';

COMMENT ON COLUMN posteringer.transaksjon_guid
IS 'Referanse til transaksjonen denne posteringen tilhorer';

COMMENT ON COLUMN posteringer.konto_guid
IS 'Kontoen som belopet posteres mot';

COMMENT ON COLUMN posteringer.belop_teller
IS 'Belop lagret som heltall (for eksempel i ore) for a unnga flyttall';

COMMENT ON COLUMN posteringer.belop_nevner
IS 'Skaleringsfaktor for belopet, vanligvis 100 for to desimaler';
