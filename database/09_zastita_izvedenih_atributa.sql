-- Skripta 9 - Zastita izvedenih atributa
BEGIN;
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
COMMIT;
