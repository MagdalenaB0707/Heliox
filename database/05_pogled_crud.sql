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
