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
