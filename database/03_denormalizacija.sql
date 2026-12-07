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
