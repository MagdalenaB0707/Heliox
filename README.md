# Heliox – Baze podataka 3

Aplikacija za demonstraciju denormalizacije, optimizacije, višemodelnosti i particionisanja baze podataka kupaca-proizvođača električne energije.

Izvorni kod: https://github.com/MagdalenaB0707/Heliox

## Preduslovi

- PostgreSQL 18 i pgAdmin 4
- Node.js (verzija korišćena tokom razvoja: 22.15.1) i npm

## 1. Baza podataka

U pgAdmin-u kreirati praznu bazu `bp3_final` (UTF-8). Otvoriti Query Tool nad tom bazom, učitati `database/BP3_instalacija.sql` i izvršiti ceo fajl. Skripta kreira strukturu, funkcije, trigere, indekse, pogled i početne podatke. Ne izvršavati je ponovo nad popunjenom bazom.

Ako se koriste pojedinačne skripte umesto objedinjene, redosled je: 01, 02, 03, 04, 05, 06, 09, 07. Skripta 07B je opciona (veći testni skup za indekse). Skripta 08 služi samo za testiranje, po blokovima; namerno neispravne naredbe izvršavati pojedinačno.

Za nezavisnu demonstraciju može se koristiti druga prazna baza, npr. `bp3_odbrana`, uz odgovarajuću promenu DB_NAME u backend konfiguraciji.

## 2. Backend

U folderu `backend` napraviti `.env` prema `.env.example` i uneti lokalnu PostgreSQL lozinku. Iz foldera projekta:

```powershell
cd backend
npm ci
npm run dev
```

Ako package-lock.json nije prisutan, koristiti `npm install` umesto `npm ci`. Provera konekcije: http://127.0.0.1:3001/api/test

## 3. Frontend

U drugom terminalu, iz foldera projekta:

```powershell
cd frontend
npm ci
npm run dev
```

Ako package-lock.json nije prisutan, koristiti `npm install`. Otvoriti http://localhost:5173. Backend i frontend moraju raditi istovremeno. Koristiti port 5173 zbog CORS konfiguracije.

## 4. Provera

Na kontrolnoj tabli očekuje se 21 tabela (uključujući particije), 1 pogled i 21 funkcija u praznoj bazi instaliranoj predviđenom skriptom. Profaktura 9001 ima ukupnu cenu 2950.00, a usluga `Prilagodjenje mernog mesta` poslednju cenu 1000.00.

Aplikacija omogućava CRUD, demonstraciju trigera i ograničenja baze, JSONB, Full-Text Search, analizu indeksa, particionisanje i pozivanje funkcija. SQL testovi nalaze se u `database/08_testovi.sql`.

Lozinka se čuva isključivo u lokalnom `.env` fajlu; taj fajl nije deo predaje.
