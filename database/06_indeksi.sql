-- Skripta 6 - Indeksi
CREATE INDEX idx_profaktura_datum ON profaktura USING btree(datumizdavanja);
CREATE INDEX idx_profaktura_komitent_hash ON profaktura USING hash(sifrakomitenta);
CREATE INDEX idx_oprema_json ON oprema USING gin(tehnickipodaci);
CREATE INDEX idx_zapisnik_tekst ON zapisnik_komisije USING gin(tekst_pretrage);
