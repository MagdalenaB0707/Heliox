-- Skripta 8 - Testovi (pokretati blok po blok, nad pocetnim podacima)
-- A - Clan komisije
BEGIN;
UPDATE clan_komisije SET imeprezime='Novo ime clana' WHERE sifclana=1;
SELECT * FROM sastav_komisije WHERE sifclana=1;
ROLLBACK;
-- B - Komitent
BEGIN;
UPDATE komitent SET nazivkomitenta='Novi naziv komitenta' WHERE sifrakomitenta=30187327;
SELECT * FROM profaktura WHERE sifrakomitenta=30187327;
ROLLBACK;
-- C - Vlasnik
BEGIN;
UPDATE vlasnik SET imeprezime='Novo ime vlasnika' WHERE sifvlasnika=10;
SELECT * FROM zapisnik_komisije WHERE sifpo IN (100,101);
UPDATE proizvodni_objekat SET sifvlasnika=11 WHERE sifpo=100;
SELECT * FROM zapisnik_komisije WHERE sifpo=100;
ROLLBACK;
-- D - Distributivno podrucje
BEGIN;
UPDATE sektor SET nazivdp='Beograd' WHERE nazivsektora='Planiranje i investicije';
SELECT * FROM resenje_o_imenovanju_komisije WHERE brojresenja=401;
ROLLBACK;
-- E - Ukupna cena
BEGIN;
SELECT brojprofakture,ukupnacena FROM profaktura WHERE brojprofakture=9001; -- 2950
UPDATE stavka_profakture_opt SET kolicina=3 WHERE brojprofakture=9001 AND rbr=1;
SELECT ukupnacena FROM profaktura WHERE brojprofakture=9001; -- 4150
UPDATE cena_usluge_opt SET iznoscene=1200 WHERE nazivusluge='Prilagodjenje mernog mesta' AND vazioddatuma='2026-01-01';
SELECT ukupnacena FROM profaktura WHERE brojprofakture=9001; -- 4870
UPDATE stopa_pdv_opt SET procenatpdv=10 WHERE vaziodstope='2026-01-01';
SELECT ukupnacena FROM profaktura WHERE brojprofakture=9001; -- 4510
DELETE FROM stavka_profakture_opt WHERE brojprofakture=9001 AND rbr=2;
SELECT ukupnacena FROM profaktura WHERE brojprofakture=9001; -- 3960
ROLLBACK;
-- F - Poslednja cena
BEGIN;
INSERT INTO cena_usluge_opt VALUES ('Prilagodjenje mernog mesta','2027-01-01',NULL,1800);
SELECT * FROM usluga_opt;
UPDATE cena_usluge_opt SET iznoscene=2000 WHERE nazivusluge='Prilagodjenje mernog mesta' AND vazioddatuma='2027-01-01';
SELECT * FROM usluga_opt;
DELETE FROM cena_usluge_opt WHERE nazivusluge='Prilagodjenje mernog mesta' AND vazioddatuma='2027-01-01';
SELECT * FROM usluga_opt;
ROLLBACK;
-- G - B-tree
EXPLAIN (ANALYZE, BUFFERS) SELECT brojprofakture,datumizdavanja FROM profaktura WHERE datumizdavanja >= DATE '2026-01-01' AND datumizdavanja < DATE '2026-04-01';
-- H - Hash
EXPLAIN (ANALYZE, BUFFERS) SELECT brojprofakture,sifrakomitenta FROM profaktura WHERE sifrakomitenta=30187327;
-- I - GIN JSONB
BEGIN;
SET LOCAL enable_seqscan=OFF;
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM oprema WHERE tehnickipodaci @> '{"broj_faza":3}';
ROLLBACK;
-- J - GIN tekst
BEGIN;
SET LOCAL enable_seqscan=OFF;
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM zapisnik_komisije WHERE tekst_pretrage @@ to_tsquery('simple','brojil:*');
ROLLBACK;
-- K - Horizontalno particionisanje
BEGIN;
INSERT INTO profaktura_part VALUES (600,'2027-06-15',30187327);
SELECT tableoid::regclass AS particija,* FROM profaktura_part;
UPDATE profaktura_part SET datumizdavanja='2025-06-15' WHERE brojprofakture=600 AND datumizdavanja='2027-06-15';
SELECT tableoid::regclass AS particija,* FROM profaktura_part WHERE brojprofakture=600; -- profaktura_2025
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM profaktura_part WHERE datumizdavanja >= '2026-01-01' AND datumizdavanja < '2027-01-01';
ROLLBACK;
-- L - Vertikalno particionisanje
BEGIN;
INSERT INTO zapisnik_pregled_opt VALUES (999,'2026-12-01','2026-11-30',401,100,'Test pogleda','Pregled zavrsen',TRUE,TRUE);
UPDATE zapisnik_pregled_opt SET zakljucak='Izmenjen zakljucak' WHERE brojzapisnika=999;
SELECT * FROM zapisnik_osnovni_opt WHERE brojzapisnika=999;
SELECT * FROM zapisnik_detalji_opt WHERE brojzapisnika=999;
DELETE FROM zapisnik_pregled_opt WHERE brojzapisnika=999;
SELECT * FROM zapisnik_pregled_opt WHERE brojzapisnika=999;
ROLLBACK;
-- M - JSONB
BEGIN;
SELECT z.brojzapisnika,o.* FROM zapisnik_komisije z JOIN oprema o USING(brojzapisnika) WHERE o.vrstaopreme='Inverter' AND (o.tehnickipodaci->>'snaga_kW')::numeric>5;
UPDATE oprema SET tehnickipodaci=jsonb_set(tehnickipodaci,'{snaga_kW}','15') WHERE brojzapisnika=1 AND vrstaopreme='Inverter';
SELECT * FROM oprema WHERE brojzapisnika=1 AND vrstaopreme='Inverter';
UPDATE oprema SET tehnickipodaci=tehnickipodaci-'mppt_ulazi' WHERE brojzapisnika=1 AND vrstaopreme='Inverter';
SELECT * FROM oprema WHERE brojzapisnika=1 AND vrstaopreme='Inverter';
ROLLBACK;
-- N - Full-Text Search
BEGIN;
SELECT * FROM zapisnik_komisije WHERE tekst_pretrage @@ to_tsquery('simple','brojil:* | dokumentacij:*');
UPDATE zapisnik_komisije SET primedbe='Potrebna je zamena invertera.' WHERE brojzapisnika=1;
SELECT * FROM zapisnik_komisije WHERE tekst_pretrage @@ to_tsquery('simple','inverter:*');
ROLLBACK;
-- O - Premestanje stavke na drugu profakturu
BEGIN;
UPDATE stavka_profakture_opt SET brojprofakture=9002 WHERE brojprofakture=9001 AND rbr=1;
SELECT brojprofakture,ukupnacena FROM profaktura WHERE brojprofakture IN (9001,9002) ORDER BY brojprofakture; -- 550, 2400
ROLLBACK;
-- P - Direktni pozivi funkcija
BEGIN;
SELECT opt_izracunaj_ukupno(9001);
SELECT opt_osvezi_poslednju_cenu('Prilagodjenje mernog mesta');
SELECT brojprofakture,ukupnacena FROM profaktura WHERE brojprofakture=9001;
SELECT * FROM usluga_opt;
ROLLBACK;
-- Ocekivane greske: izvrsavati pojedinacno (ukloniti --)
-- UPDATE sastav_komisije SET imeprezime='Test' WHERE brojzapisnika=101 AND sifclana=1;
-- UPDATE profaktura SET nazivkomitenta='Test' WHERE brojprofakture=9001;
-- UPDATE zapisnik_komisije SET imeprezimevlasnika='Test' WHERE brojzapisnika=1;
-- UPDATE resenje_o_imenovanju_komisije SET nazivdp='Beograd' WHERE brojresenja=401;
-- UPDATE profaktura SET ukupnacena=100 WHERE brojprofakture=9001;
-- UPDATE usluga_opt SET poslednjacena=5000 WHERE nazivusluge='Prilagodjenje mernog mesta';
-- INSERT INTO profaktura_part VALUES (601,'2030-01-01',30187327);
-- UPDATE oprema SET tehnickipodaci='[]' WHERE brojzapisnika=1 AND vrstaopreme='Inverter';
-- INSERT INTO clan_komisije VALUES (1,'Duplikat');
-- INSERT INTO proizvodni_objekat VALUES (999,999999);
-- INSERT INTO clan_komisije VALUES (999,NULL);
-- INSERT INTO clan_komisije VALUES ('abc','Test');
-- UPDATE zapisnik_komisije SET tekst_pretrage='test' WHERE brojzapisnika=1;
-- INSERT INTO profaktura(brojprofakture,datumizdavanja,sifrakomitenta,ukupnacena) VALUES (9999,'2026-12-07',30187327,5000);
-- INSERT INTO usluga_opt VALUES ('Test usluga','kom',5000);
-- Novi strani kljucevi (23503)
-- INSERT INTO profaktura_part VALUES (9999,'2026-12-07',999999);
-- UPDATE zapisnik_osnovni_opt SET brojresenja=999999 WHERE brojzapisnika=101;
-- UPDATE zapisnik_osnovni_opt SET sifpo=999999 WHERE brojzapisnika=101;
