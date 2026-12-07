-- Heliox - instalacija u praznoj bazi
BEGIN;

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

-- Skripta 2 - Pogled
CREATE VIEW zapisnik_pregled_opt AS
SELECT o.*, d.primedbe, d.zakljucak, d.potvrdauskladjenosti, d.pogonskaspremnost
FROM zapisnik_osnovni_opt o LEFT JOIN zapisnik_detalji_opt d USING (brojzapisnika);

-- Skripta 3 - Denormalizacija
CREATE OR REPLACE FUNCTION f_zabrana_izmene() RETURNS trigger AS $$
BEGIN
    IF pg_trigger_depth() = 1 THEN RAISE EXCEPTION 'Direktna izmena redundantnog atributa nije dozvoljena.'; END IF;
    RETURN NEW;
END; $$ LANGUAGE plpgsql;

-- A - Sastav komisije
CREATE FUNCTION f_sastav_popuni() RETURNS trigger AS $$ BEGIN
    SELECT imeprezime INTO NEW.imeprezime FROM clan_komisije WHERE sifclana=NEW.sifclana;
    RETURN NEW;
END; $$ LANGUAGE plpgsql;
CREATE FUNCTION f_clan_kaskada() RETURNS trigger AS $$ BEGIN
    UPDATE sastav_komisije SET imeprezime=NEW.imeprezime WHERE sifclana=NEW.sifclana;
    RETURN NEW;
END; $$ LANGUAGE plpgsql;
CREATE TRIGGER tbi_sastav_komisije BEFORE INSERT OR UPDATE OF sifclana ON sastav_komisije FOR EACH ROW EXECUTE FUNCTION f_sastav_popuni();
CREATE TRIGGER tbu_sastav_imeprezime BEFORE UPDATE OF imeprezime ON sastav_komisije FOR EACH ROW EXECUTE FUNCTION f_zabrana_izmene();
CREATE TRIGGER tau_clan_komisije AFTER UPDATE OF imeprezime ON clan_komisije FOR EACH ROW EXECUTE FUNCTION f_clan_kaskada();

-- B - Profaktura
CREATE FUNCTION f_profaktura_popuni() RETURNS trigger AS $$ BEGIN
    SELECT nazivkomitenta INTO NEW.nazivkomitenta FROM komitent WHERE sifrakomitenta=NEW.sifrakomitenta;
    RETURN NEW;
END; $$ LANGUAGE plpgsql;
CREATE FUNCTION f_komitent_kaskada() RETURNS trigger AS $$ BEGIN
    UPDATE profaktura SET nazivkomitenta=NEW.nazivkomitenta WHERE sifrakomitenta=NEW.sifrakomitenta;
    RETURN NEW;
END; $$ LANGUAGE plpgsql;
CREATE TRIGGER tbi_profaktura BEFORE INSERT OR UPDATE OF sifrakomitenta ON profaktura FOR EACH ROW EXECUTE FUNCTION f_profaktura_popuni();
CREATE TRIGGER tbu_profaktura_naziv BEFORE UPDATE OF nazivkomitenta ON profaktura FOR EACH ROW EXECUTE FUNCTION f_zabrana_izmene();
CREATE TRIGGER tau_komitent AFTER UPDATE OF nazivkomitenta ON komitent FOR EACH ROW EXECUTE FUNCTION f_komitent_kaskada();

-- C - Vlasnik
CREATE FUNCTION f_zapisnik_popuni() RETURNS trigger AS $$ BEGIN
    SELECT v.imeprezime INTO NEW.imeprezimevlasnika FROM proizvodni_objekat p JOIN vlasnik v USING(sifvlasnika) WHERE p.sifpo=NEW.sifpo;
    RETURN NEW;
END; $$ LANGUAGE plpgsql;
CREATE FUNCTION f_po_kaskada() RETURNS trigger AS $$ BEGIN
    UPDATE zapisnik_komisije SET imeprezimevlasnika=(SELECT imeprezime FROM vlasnik WHERE sifvlasnika=NEW.sifvlasnika) WHERE sifpo=NEW.sifpo;
    RETURN NEW;
END; $$ LANGUAGE plpgsql;
CREATE FUNCTION f_vlasnik_kaskada() RETURNS trigger AS $$ BEGIN
    UPDATE zapisnik_komisije SET imeprezimevlasnika=NEW.imeprezime WHERE sifpo IN (SELECT sifpo FROM proizvodni_objekat WHERE sifvlasnika=NEW.sifvlasnika);
    RETURN NEW;
END; $$ LANGUAGE plpgsql;
CREATE TRIGGER tbi_zapisnik_komisije BEFORE INSERT OR UPDATE OF sifpo ON zapisnik_komisije FOR EACH ROW EXECUTE FUNCTION f_zapisnik_popuni();
CREATE TRIGGER tbu_zapisnik_vlasnik BEFORE UPDATE OF imeprezimevlasnika ON zapisnik_komisije FOR EACH ROW EXECUTE FUNCTION f_zabrana_izmene();
CREATE TRIGGER tau_proizvodni_objekat AFTER UPDATE OF sifvlasnika ON proizvodni_objekat FOR EACH ROW EXECUTE FUNCTION f_po_kaskada();
CREATE TRIGGER tau_vlasnik AFTER UPDATE OF imeprezime ON vlasnik FOR EACH ROW EXECUTE FUNCTION f_vlasnik_kaskada();

-- D - Distributivno podrucje
CREATE FUNCTION f_resenje_dp_popuni() RETURNS trigger AS $$ BEGIN
    SELECT nazivdp INTO STRICT NEW.nazivdp FROM sektor WHERE nazivsektora=NEW.nazivsektora;
    RETURN NEW;
END; $$ LANGUAGE plpgsql;
CREATE FUNCTION f_sektor_dp_kaskada() RETURNS trigger AS $$ BEGIN
    UPDATE resenje_o_imenovanju_komisije SET nazivdp=NEW.nazivdp WHERE nazivsektora=NEW.nazivsektora;
    RETURN NEW;
END; $$ LANGUAGE plpgsql;
CREATE TRIGGER tbi_resenje_dp BEFORE INSERT OR UPDATE OF nazivsektora ON resenje_o_imenovanju_komisije FOR EACH ROW EXECUTE FUNCTION f_resenje_dp_popuni();
CREATE TRIGGER tbu_resenje_dp BEFORE UPDATE OF nazivdp ON resenje_o_imenovanju_komisije FOR EACH ROW EXECUTE FUNCTION f_zabrana_izmene();
CREATE TRIGGER tau_sektor_dp AFTER UPDATE OF nazivdp ON sektor FOR EACH ROW EXECUTE FUNCTION f_sektor_dp_kaskada();

-- Skripta 4 - Logicka optimizacija
CREATE FUNCTION opt_izracunaj_ukupno(p_broj INTEGER) RETURNS void AS $$ BEGIN
    UPDATE profaktura SET ukupnacena=(SELECT COALESCE(ROUND(SUM(s.kolicina*c.iznoscene*(1+p.procenatpdv/100)),2),0) FROM stavka_profakture_opt s JOIN cena_usluge_opt c USING(nazivusluge,vazioddatuma) JOIN stopa_pdv_opt p USING(vaziodstope) WHERE s.brojprofakture=p_broj) WHERE brojprofakture=p_broj;
END; $$ LANGUAGE plpgsql;
CREATE FUNCTION opt_stavka_promena() RETURNS trigger AS $$ BEGIN
    IF TG_OP = 'DELETE' THEN
        PERFORM opt_izracunaj_ukupno(OLD.brojprofakture);
    ELSIF TG_OP = 'INSERT' THEN
        PERFORM opt_izracunaj_ukupno(NEW.brojprofakture);
    ELSE
        PERFORM opt_izracunaj_ukupno(NEW.brojprofakture);
        IF OLD.brojprofakture IS DISTINCT FROM NEW.brojprofakture THEN
            PERFORM opt_izracunaj_ukupno(OLD.brojprofakture);
        END IF;
    END IF;
    RETURN NULL;
END; $$ LANGUAGE plpgsql;
CREATE FUNCTION opt_promena_cene() RETURNS trigger AS $$ DECLARE b INTEGER; BEGIN
    FOR b IN SELECT DISTINCT brojprofakture FROM stavka_profakture_opt WHERE nazivusluge=NEW.nazivusluge AND vazioddatuma=NEW.vazioddatuma LOOP PERFORM opt_izracunaj_ukupno(b); END LOOP;
    RETURN NEW;
END; $$ LANGUAGE plpgsql;
CREATE FUNCTION opt_promena_pdv() RETURNS trigger AS $$ DECLARE b INTEGER; BEGIN
    FOR b IN SELECT DISTINCT brojprofakture FROM stavka_profakture_opt WHERE vaziodstope=NEW.vaziodstope LOOP PERFORM opt_izracunaj_ukupno(b); END LOOP;
    RETURN NEW;
END; $$ LANGUAGE plpgsql;
CREATE FUNCTION opt_zabrani_rucnu_cenu() RETURNS trigger AS $$ BEGIN
    IF pg_trigger_depth()=1 THEN RAISE EXCEPTION 'Direktna izmena UkupnaCena nije dozvoljena.'; END IF;
    RETURN NEW;
END; $$ LANGUAGE plpgsql;
CREATE TRIGGER opt_stavka_odrzavanje AFTER INSERT OR UPDATE OR DELETE ON stavka_profakture_opt FOR EACH ROW EXECUTE FUNCTION opt_stavka_promena();
CREATE TRIGGER opt_cena_azuriranje AFTER UPDATE OF iznoscene ON cena_usluge_opt FOR EACH ROW EXECUTE FUNCTION opt_promena_cene();
CREATE TRIGGER opt_pdv_azuriranje AFTER UPDATE OF procenatpdv ON stopa_pdv_opt FOR EACH ROW EXECUTE FUNCTION opt_promena_pdv();
CREATE TRIGGER opt_zastita_ukupne_cene BEFORE UPDATE OF ukupnacena ON profaktura FOR EACH ROW EXECUTE FUNCTION opt_zabrani_rucnu_cenu();

-- Poslednja cena
CREATE FUNCTION opt_osvezi_poslednju_cenu(p_naziv TEXT) RETURNS void AS $$ BEGIN
    UPDATE usluga_opt SET poslednjacena=(SELECT iznoscene FROM cena_usluge_opt WHERE nazivusluge=p_naziv ORDER BY vazioddatuma DESC LIMIT 1) WHERE nazivusluge=p_naziv;
END; $$ LANGUAGE plpgsql;
CREATE FUNCTION opt_cena_poslednja_trg() RETURNS trigger AS $$ BEGIN
    IF TG_OP = 'DELETE' THEN
        PERFORM opt_osvezi_poslednju_cenu(OLD.nazivusluge);
    ELSIF TG_OP = 'INSERT' THEN
        PERFORM opt_osvezi_poslednju_cenu(NEW.nazivusluge);
    ELSE
        PERFORM opt_osvezi_poslednju_cenu(NEW.nazivusluge);
        IF OLD.nazivusluge IS DISTINCT FROM NEW.nazivusluge THEN
            PERFORM opt_osvezi_poslednju_cenu(OLD.nazivusluge);
        END IF;
    END IF;
    RETURN NULL;
END; $$ LANGUAGE plpgsql;
CREATE FUNCTION opt_zabrani_rucnu_poslednju_cenu() RETURNS trigger AS $$ BEGIN
    IF pg_trigger_depth()=1 THEN RAISE EXCEPTION 'Direktna izmena PoslednjaCena nije dozvoljena.'; END IF;
    RETURN NEW;
END; $$ LANGUAGE plpgsql;
CREATE TRIGGER opt_cena_poslednja AFTER INSERT OR UPDATE OR DELETE ON cena_usluge_opt FOR EACH ROW EXECUTE FUNCTION opt_cena_poslednja_trg();
CREATE TRIGGER opt_zastita_poslednje_cene BEFORE UPDATE OF poslednjacena ON usluga_opt FOR EACH ROW EXECUTE FUNCTION opt_zabrani_rucnu_poslednju_cenu();

-- Skripta 5 - INSTEAD OF triger
CREATE FUNCTION f_zapisnik_pregled_crud() RETURNS trigger AS $$ BEGIN
    IF TG_OP='DELETE' THEN
        DELETE FROM zapisnik_detalji_opt WHERE brojzapisnika=OLD.brojzapisnika;
        DELETE FROM zapisnik_osnovni_opt WHERE brojzapisnika=OLD.brojzapisnika;
        RETURN OLD;
    ELSIF TG_OP='INSERT' THEN
        INSERT INTO zapisnik_osnovni_opt VALUES (NEW.brojzapisnika,NEW.datumzapisnika,NEW.datumpregleda,NEW.brojresenja,NEW.sifpo);
    ELSE
        IF OLD.brojzapisnika IS DISTINCT FROM NEW.brojzapisnika THEN
            DELETE FROM zapisnik_detalji_opt WHERE brojzapisnika=OLD.brojzapisnika;
        END IF;
        UPDATE zapisnik_osnovni_opt SET brojzapisnika=NEW.brojzapisnika,datumzapisnika=NEW.datumzapisnika,datumpregleda=NEW.datumpregleda,brojresenja=NEW.brojresenja,sifpo=NEW.sifpo WHERE brojzapisnika=OLD.brojzapisnika;
    END IF;
    INSERT INTO zapisnik_detalji_opt VALUES (NEW.brojzapisnika,NEW.primedbe,NEW.zakljucak,NEW.potvrdauskladjenosti,NEW.pogonskaspremnost)
    ON CONFLICT (brojzapisnika) DO UPDATE SET primedbe=EXCLUDED.primedbe,zakljucak=EXCLUDED.zakljucak,potvrdauskladjenosti=EXCLUDED.potvrdauskladjenosti,pogonskaspremnost=EXCLUDED.pogonskaspremnost;
    RETURN NEW;
END; $$ LANGUAGE plpgsql;
CREATE TRIGGER trg_zapisnik_pregled_crud INSTEAD OF INSERT OR UPDATE OR DELETE ON zapisnik_pregled_opt FOR EACH ROW EXECUTE FUNCTION f_zapisnik_pregled_crud();

-- Skripta 6 - Indeksi
CREATE INDEX idx_profaktura_datum ON profaktura USING btree(datumizdavanja);
CREATE INDEX idx_profaktura_komitent_hash ON profaktura USING hash(sifrakomitenta);
CREATE INDEX idx_oprema_json ON oprema USING gin(tehnickipodaci);
CREATE INDEX idx_zapisnik_tekst ON zapisnik_komisije USING gin(tekst_pretrage);

-- Skripta 9 - Zastita izvedenih atributa
-- Ukupna cena
CREATE OR REPLACE FUNCTION opt_postavi_ukupnu_cenu() RETURNS trigger AS $$
BEGIN
    IF TG_OP = 'INSERT' THEN
        IF NEW.ukupnacena IS DISTINCT FROM 0 THEN
            RAISE EXCEPTION 'Direktan unos UkupnaCena nije dozvoljen.';
        END IF;
    END IF;
    SELECT COALESCE(ROUND(SUM(s.kolicina * c.iznoscene * (1 + p.procenatpdv / 100)),2),0)
    INTO NEW.ukupnacena
    FROM stavka_profakture_opt s JOIN cena_usluge_opt c ON s.nazivusluge=c.nazivusluge AND s.vazioddatuma=c.vazioddatuma
    JOIN stopa_pdv_opt p ON s.vaziodstope=p.vaziodstope
    WHERE s.brojprofakture=NEW.brojprofakture;
    RETURN NEW;
END; $$ LANGUAGE plpgsql;
DROP TRIGGER IF EXISTS opt_postavljanje_ukupne_cene ON profaktura;
CREATE TRIGGER opt_postavljanje_ukupne_cene BEFORE INSERT OR UPDATE OF datumizdavanja ON profaktura FOR EACH ROW EXECUTE FUNCTION opt_postavi_ukupnu_cenu();
CREATE OR REPLACE FUNCTION opt_izracunaj_ukupno(p_broj INTEGER) RETURNS void AS $$ BEGIN
    UPDATE profaktura SET datumizdavanja=datumizdavanja WHERE brojprofakture=p_broj;
END; $$ LANGUAGE plpgsql;
CREATE OR REPLACE FUNCTION opt_zabrani_rucnu_cenu() RETURNS trigger AS $$ BEGIN
    RAISE EXCEPTION 'Direktna izmena UkupnaCena nije dozvoljena.';
END; $$ LANGUAGE plpgsql;
-- Poslednja cena
CREATE OR REPLACE FUNCTION opt_postavi_poslednju_cenu() RETURNS trigger AS $$ BEGIN
    IF TG_OP='INSERT' THEN
        IF NEW.poslednjacena IS NOT NULL THEN RAISE EXCEPTION 'Direktan unos PoslednjaCena nije dozvoljen.'; END IF;
    END IF;
    SELECT iznoscene INTO NEW.poslednjacena FROM cena_usluge_opt WHERE nazivusluge=NEW.nazivusluge ORDER BY vazioddatuma DESC LIMIT 1;
    RETURN NEW;
END; $$ LANGUAGE plpgsql;
DROP TRIGGER IF EXISTS opt_postavljanje_poslednje_cene ON usluga_opt;
CREATE TRIGGER opt_postavljanje_poslednje_cene BEFORE INSERT OR UPDATE OF jedinicamere ON usluga_opt FOR EACH ROW EXECUTE FUNCTION opt_postavi_poslednju_cenu();
CREATE OR REPLACE FUNCTION opt_osvezi_poslednju_cenu(p_naziv TEXT) RETURNS void AS $$ BEGIN
    UPDATE usluga_opt SET jedinicamere=jedinicamere WHERE nazivusluge=p_naziv;
END; $$ LANGUAGE plpgsql;
CREATE OR REPLACE FUNCTION opt_zabrani_rucnu_poslednju_cenu() RETURNS trigger AS $$ BEGIN
    RAISE EXCEPTION 'Direktna izmena PoslednjaCena nije dozvoljena.';
END; $$ LANGUAGE plpgsql;

-- Skripta 7 - Pocetni podaci
INSERT INTO clan_komisije VALUES (1,'Petar Petrovic'),(2,'Jovana Jovic'),(3,'Mira Miric');
INSERT INTO vlasnik VALUES (10,'Marko Markovic'),(11,'Ana Anic');
INSERT INTO proizvodni_objekat VALUES (100,10),(101,10),(102,11);
INSERT INTO zapisnik_komisije(brojzapisnika,datumzapisnika,sifpo,datumpregleda,primedbe,zakljucak) VALUES
(101,'2026-10-02',100,'2026-10-01',NULL,NULL),(102,'2026-10-05',101,'2026-10-04',NULL,NULL),(103,'2026-10-08',102,'2026-10-07',NULL,NULL),
(1,'2026-10-02',100,'2026-10-01','Nema primedbi na izvedene radove.','Solarna elektrana je pogonski spremna.'),
(2,'2026-10-05',101,'2026-10-04','Utvrđena neispravnost brojila.','Potrebna je zamena brojila.'),
(3,'2026-10-08',102,'2026-10-07','Nedostaje tehnička dokumentacija.','Potrebno je dopuniti dokumentaciju.');
INSERT INTO sastav_komisije(brojzapisnika,sifclana,funkcija) VALUES (101,1,'Predsednik'),(101,2,'Clan'),(102,1,'Clan');
INSERT INTO komitent VALUES (30187327,'Kupac proizvodjac do 10,8 kW DP'),(30187328,'Drugi komitent');
INSERT INTO profaktura(brojprofakture,datumizdavanja,sifrakomitenta) VALUES (501,'2026-10-10',30187327),(502,'2026-10-11',30187327),(9001,'2026-11-01',30187327),(9002,'2026-11-02',30187328);
INSERT INTO distributivno_podrucje VALUES ('Banovo brdo'),('Beograd');
INSERT INTO sektor VALUES ('Planiranje i investicije','Banovo brdo'),('Tehnicka sluzba','Beograd');
INSERT INTO resenje_o_imenovanju_komisije(brojresenja,nazivsektora) VALUES (401,'Planiranje i investicije'),(402,'Tehnicka sluzba');
INSERT INTO usluga_opt(nazivusluge,jedinicamere) VALUES ('Prilagodjenje mernog mesta','kom'),('Dodatna usluga','kom');
INSERT INTO cena_usluge_opt VALUES ('Prilagodjenje mernog mesta','2026-01-01',NULL,1000),('Dodatna usluga','2026-01-01',NULL,500);
INSERT INTO stopa_pdv_opt VALUES ('2026-01-01',NULL,20),('2026-07-01',NULL,10);
INSERT INTO stavka_profakture_opt VALUES (9001,1,2,'Prilagodjenje mernog mesta','2026-01-01','2026-01-01'),(9001,2,1,'Dodatna usluga','2026-01-01','2026-07-01');
INSERT INTO profaktura_part VALUES (501,'2025-10-10',30187327),(502,'2026-10-11',30187327),(503,'2027-03-01',30187328);
INSERT INTO zapisnik_osnovni_opt VALUES (101,'2026-10-02','2026-10-01',401,100),(102,'2026-10-05','2026-10-04',402,101);
INSERT INTO zapisnik_detalji_opt VALUES (101,'Nema primedbi.','Pregled zavrsen.',TRUE,TRUE),(102,'Potrebna dopuna.','Pregled nije zavrsen.',FALSE,FALSE);
INSERT INTO oprema VALUES
(1,'Solarni panel','LONGi','LR5','{"snaga_W":450,"tip_celija":"monokristalni","efikasnost":21.5}','SP001'),
(1,'Inverter','Huawei','SUN2000','{"snaga_kW":10,"broj_faza":3,"mppt_ulazi":2,"efikasnost":98}','INV001'),
(2,'Brojilo','Iskra','MT174','{"broj_faza":3,"klasa_tacnosti":1,"dvosmerno_merenje":true}','BR001'),
(3,'Inverter','Fronius','Primo','{"snaga_kW":3,"broj_faza":1,"mppt_ulazi":2}','INV002');

COMMIT;
