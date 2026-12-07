-- Skripta 2 - Pogled
CREATE VIEW zapisnik_pregled_opt AS
SELECT o.*, d.primedbe, d.zakljucak, d.potvrdauskladjenosti, d.pogonskaspremnost
FROM zapisnik_osnovni_opt o LEFT JOIN zapisnik_detalji_opt d USING (brojzapisnika);
