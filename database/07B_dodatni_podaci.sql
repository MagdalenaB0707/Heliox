-- Skripta 7B - Opcioni podaci za indekse
INSERT INTO komitent SELECT 40000000+i,'Test komitent '||i FROM generate_series(1,100) i;
INSERT INTO profaktura(brojprofakture,datumizdavanja,sifrakomitenta)
SELECT 100000+i,DATE '2020-01-01'+(i%2922),40000001+(i%100) FROM generate_series(1,40000) i;
ANALYZE profaktura;
