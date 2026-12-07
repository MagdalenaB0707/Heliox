-- Skripta 1 - Tabele
CREATE TABLE clan_komisije (sifclana INTEGER PRIMARY KEY, imeprezime VARCHAR(100) NOT NULL);
CREATE TABLE vlasnik (sifvlasnika INTEGER PRIMARY KEY, imeprezime VARCHAR(100) NOT NULL);
CREATE TABLE proizvodni_objekat (sifpo INTEGER PRIMARY KEY, sifvlasnika INTEGER NOT NULL REFERENCES vlasnik(sifvlasnika));
CREATE TABLE komitent (sifrakomitenta INTEGER PRIMARY KEY, nazivkomitenta VARCHAR(100) NOT NULL);
CREATE TABLE zapisnik_komisije (
    brojzapisnika INTEGER PRIMARY KEY, datumzapisnika DATE,
    sifpo INTEGER NOT NULL REFERENCES proizvodni_objekat(sifpo),
    imeprezimevlasnika VARCHAR(100), datumpregleda DATE, primedbe TEXT, zakljucak TEXT,
    tekst_pretrage TSVECTOR GENERATED ALWAYS AS (to_tsvector('simple', coalesce(primedbe,'') || ' ' || coalesce(zakljucak,''))) STORED
);
CREATE TABLE sastav_komisije (
    brojzapisnika INTEGER REFERENCES zapisnik_komisije(brojzapisnika),
    sifclana INTEGER REFERENCES clan_komisije(sifclana),
    funkcija VARCHAR(50), imeprezime VARCHAR(100), PRIMARY KEY (brojzapisnika,sifclana)
);
CREATE TABLE profaktura (
    brojprofakture INTEGER PRIMARY KEY, datumizdavanja DATE,
    sifrakomitenta INTEGER NOT NULL REFERENCES komitent(sifrakomitenta),
    nazivkomitenta VARCHAR(100), ukupnacena NUMERIC(14,2) NOT NULL DEFAULT 0
);
CREATE TABLE distributivno_podrucje (nazivdp VARCHAR(100) PRIMARY KEY);
CREATE TABLE sektor (nazivsektora VARCHAR(100) PRIMARY KEY, nazivdp VARCHAR(100) NOT NULL REFERENCES distributivno_podrucje(nazivdp));
CREATE TABLE resenje_o_imenovanju_komisije (brojresenja INTEGER PRIMARY KEY, nazivsektora VARCHAR(100) NOT NULL REFERENCES sektor(nazivsektora), nazivdp VARCHAR(100) NOT NULL REFERENCES distributivno_podrucje(nazivdp));
CREATE TABLE usluga_opt (nazivusluge TEXT PRIMARY KEY, jedinicamere TEXT, poslednjacena NUMERIC(12,2));
CREATE TABLE cena_usluge_opt (nazivusluge TEXT REFERENCES usluga_opt(nazivusluge), vazioddatuma DATE, vazidodatuma DATE, iznoscene NUMERIC(12,2) NOT NULL, PRIMARY KEY (nazivusluge,vazioddatuma));
CREATE TABLE stopa_pdv_opt (vaziodstope DATE PRIMARY KEY, vazidostope DATE, procenatpdv NUMERIC(5,2) NOT NULL);
CREATE TABLE stavka_profakture_opt (
    brojprofakture INTEGER REFERENCES profaktura(brojprofakture), rbr INTEGER,
    kolicina NUMERIC(12,2) NOT NULL CHECK (kolicina >= 0), nazivusluge TEXT NOT NULL,
    vazioddatuma DATE NOT NULL, vaziodstope DATE NOT NULL REFERENCES stopa_pdv_opt(vaziodstope),
    PRIMARY KEY (brojprofakture,rbr), FOREIGN KEY (nazivusluge,vazioddatuma) REFERENCES cena_usluge_opt(nazivusluge,vazioddatuma)
);
CREATE TABLE profaktura_part (
    brojprofakture INTEGER NOT NULL, datumizdavanja DATE NOT NULL, sifrakomitenta INTEGER,
    PRIMARY KEY (brojprofakture,datumizdavanja),
    CONSTRAINT fk_profaktura_part_komitent FOREIGN KEY (sifrakomitenta) REFERENCES komitent(sifrakomitenta)
) PARTITION BY RANGE (datumizdavanja);
CREATE TABLE profaktura_2025 PARTITION OF profaktura_part FOR VALUES FROM ('2025-01-01') TO ('2026-01-01');
CREATE TABLE profaktura_2026 PARTITION OF profaktura_part FOR VALUES FROM ('2026-01-01') TO ('2027-01-01');
CREATE TABLE profaktura_2027 PARTITION OF profaktura_part FOR VALUES FROM ('2027-01-01') TO ('2028-01-01');
CREATE TABLE zapisnik_osnovni_opt (
    brojzapisnika INTEGER PRIMARY KEY, datumzapisnika DATE, datumpregleda DATE, brojresenja INTEGER, sifpo INTEGER,
    CONSTRAINT fk_zapisnik_osnovni_resenje FOREIGN KEY (brojresenja) REFERENCES resenje_o_imenovanju_komisije(brojresenja),
    CONSTRAINT fk_zapisnik_osnovni_po FOREIGN KEY (sifpo) REFERENCES proizvodni_objekat(sifpo)
);
CREATE TABLE zapisnik_detalji_opt (brojzapisnika INTEGER PRIMARY KEY REFERENCES zapisnik_osnovni_opt(brojzapisnika), primedbe TEXT, zakljucak TEXT, potvrdauskladjenosti BOOLEAN, pogonskaspremnost BOOLEAN);
CREATE TABLE oprema (brojzapisnika INTEGER REFERENCES zapisnik_komisije(brojzapisnika), vrstaopreme VARCHAR(100), proizvodjac VARCHAR(100), model VARCHAR(100), tehnickipodaci JSONB, serijskibroj VARCHAR(100), PRIMARY KEY (brojzapisnika,vrstaopreme), CHECK (jsonb_typeof(tehnickipodaci) = 'object'));
