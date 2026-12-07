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
