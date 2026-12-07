import { useState } from "react";
import { Search, Save, Trash2 } from "lucide-react";
import type { FormEvent } from "react";

import { apiRequest } from "../api/client";
import type { RecordData } from "../types";

import ErrorMessage from "../components/ErrorMessage";
import QueryResults from "../components/QueryResults";

type UpdateResponse = {
    affectedRows: number;
    rows: RecordData[];
};

export default function Jsonb() {
    // Hibridna pretraga

    const [snaga, setSnaga] = useState("5");

    const [inverteri, setInverteri] = useState<RecordData[] | null>(null);

    const [inverterError, setInverterError] = useState<unknown>(null);

    // JSONB pretraga

    const [kriterijum, setKriterijum] = useState('{"broj_faza": 3}');

    const [oprema, setOprema] = useState<RecordData[] | null>(null);

    const [searchError, setSearchError] = useState<unknown>(null);

    // Izmena JSON atributa

    const [brojZapisnika, setBrojZapisnika] = useState("1");

    const [vrstaOpreme, setVrstaOpreme] = useState("Inverter");

    const [kljuc, setKljuc] = useState("snaga_kW");

    const [vrednost, setVrednost] = useState("15");

    const [updateResult, setUpdateResult] = useState<UpdateResponse | null>(
        null,
    );

    const [updateError, setUpdateError] = useState<unknown>(null);

    // Brisanje JSON atributa

    const [deleteBrojZapisnika, setDeleteBrojZapisnika] = useState("1");

    const [deleteVrstaOpreme, setDeleteVrstaOpreme] = useState("Inverter");

    const [deleteKljuc, setDeleteKljuc] = useState("mppt_ulazi");

    const [deleteResult, setDeleteResult] = useState<UpdateResponse | null>(
        null,
    );

    const [deleteError, setDeleteError] = useState<unknown>(null);

    // 1. Hibridni upit

    async function searchInverters(event: FormEvent) {
        event.preventDefault();

        setInverterError(null);
        setInverteri(null);

        try {
            const result = await apiRequest<RecordData[]>(
                `/jsonb/inverteri?snaga=${encodeURIComponent(snaga)}`,
            );

            setInverteri(result);
        } catch (err) {
            setInverterError(err);
        }
    }

    // 2. Pretraga JSON dokumenata

    async function searchJson(event: FormEvent) {
        event.preventDefault();

        setSearchError(null);
        setOprema(null);

        try {
            const result = await apiRequest<RecordData[]>("/jsonb/pretraga", {
                method: "POST",
                body: JSON.stringify({
                    kriterijum,
                }),
            });

            setOprema(result);
        } catch (err) {
            setSearchError(err);
        }
    }

    // 3. Izmena JSON atributa

    async function updateAttribute(event: FormEvent) {
        event.preventDefault();

        setUpdateError(null);
        setUpdateResult(null);

        try {
            const result = await apiRequest<UpdateResponse>("/jsonb/atribut", {
                method: "PUT",
                body: JSON.stringify({
                    brojzapisnika: brojZapisnika,
                    vrstaopreme: vrstaOpreme,
                    kljuc,
                    vrednost,
                }),
            });

            setUpdateResult(result);
        } catch (err) {
            setUpdateError(err);
        }
    }

    // Brisanje JSON atributa

    async function deleteAttribute(event: FormEvent) {
        event.preventDefault();

        setDeleteError(null);
        setDeleteResult(null);

        try {
            const result = await apiRequest<UpdateResponse>("/jsonb/atribut", {
                method: "DELETE",
                body: JSON.stringify({
                    brojzapisnika: deleteBrojZapisnika,
                    vrstaopreme: deleteVrstaOpreme,
                    kljuc: deleteKljuc,
                }),
            });

            setDeleteResult(result);
        } catch (err) {
            setDeleteError(err);
        }
    }

    return (
        <div>
            <h1>JSONB – Višemodelnost</h1>

            <p className="subtitle">
                Integracija relacionog i dokumentnog modela podataka u
                PostgreSQL-u
            </p>

            {/* 1. HIBRIDNI UPIT */}

            <section className="panel">
                <h2>1. Hibridna pretraga invertera</h2>

                <p>
                    Prikaz invertera čija je snaga veća od zadate vrednosti,
                    kombinovanjem relacionih tabela i JSONB atributa.
                </p>

                <pre className="sql-preview">{`SELECT z.brojzapisnika, z.datumpregleda,
       o.vrstaopreme, o.proizvodjac, o.model,
       o.tehnickipodaci ->> 'snaga_kW' AS snaga_kw,
       o.tehnickipodaci ->> 'broj_faza' AS broj_faza
FROM zapisnik_komisije z
JOIN oprema o ON z.brojzapisnika = o.brojzapisnika
WHERE o.vrstaopreme = 'Inverter'
AND (o.tehnickipodaci ->> 'snaga_kW')::NUMERIC > $1::NUMERIC;`}</pre>

                <form onSubmit={searchInverters} noValidate>
                    <div className="query-form">
                        <div className="query-field">
                            <label>Minimalna snaga (kW)</label>

                            <input
                                type="text"
                                value={snaga}
                                onChange={(event) =>
                                    setSnaga(event.target.value)
                                }
                            />
                        </div>

                        <button className="primary-button">
                            <Search size={17} />
                            Pretraži
                        </button>
                    </div>
                </form>

                <ErrorMessage error={inverterError} />

                <QueryResults rows={inverteri} />
            </section>

            {/* 2. JSONB PRETRAGA */}

            <section className="panel">
                <h2>2. Pretraga JSON dokumenata</h2>

                <p>
                    Operator @&gt; proverava da li JSONB dokument sadrži zadate
                    podatke.
                </p>

                <pre className="sql-preview">{`SELECT *
FROM oprema
WHERE tehnickipodaci @> $1::JSONB;`}</pre>

                <form onSubmit={searchJson} noValidate>
                    <div className="query-field">
                        <label>JSON kriterijum</label>

                        <textarea
                            rows={4}
                            value={kriterijum}
                            onChange={(event) =>
                                setKriterijum(event.target.value)
                            }
                        />
                    </div>

                    <button className="primary-button">
                        <Search size={17} />
                        Pretraži dokumente
                    </button>
                </form>

                <ErrorMessage error={searchError} />

                <QueryResults rows={oprema} />
            </section>

            {/* 3. IZMENA JSON ATRIBUTA */}

            <section className="panel">
                <h2>3. Izmena pojedinačnog JSON atributa</h2>

                <p>
                    Funkcija jsonb_set omogućava izmenu ili dodavanje atributa
                    bez zamene celog JSON dokumenta.
                </p>

                <pre className="sql-preview">{`UPDATE oprema
SET tehnickipodaci = jsonb_set(
    tehnickipodaci,
    ARRAY[$3::TEXT],
    $4::JSONB,
    TRUE
)
WHERE brojzapisnika = $1
AND vrstaopreme = $2
RETURNING *;`}</pre>

                <form onSubmit={updateAttribute} noValidate>
                    <div className="query-grid">
                        <div className="query-field">
                            <label>Broj zapisnika</label>

                            <input
                                type="text"
                                value={brojZapisnika}
                                onChange={(event) =>
                                    setBrojZapisnika(event.target.value)
                                }
                            />
                        </div>

                        <div className="query-field">
                            <label>Vrsta opreme</label>

                            <input
                                type="text"
                                value={vrstaOpreme}
                                onChange={(event) =>
                                    setVrstaOpreme(event.target.value)
                                }
                            />
                        </div>

                        <div className="query-field">
                            <label>JSON ključ</label>

                            <input
                                type="text"
                                value={kljuc}
                                onChange={(event) =>
                                    setKljuc(event.target.value)
                                }
                            />
                        </div>

                        <div className="query-field">
                            <label>Nova JSON vrednost</label>

                            <input
                                type="text"
                                value={vrednost}
                                onChange={(event) =>
                                    setVrednost(event.target.value)
                                }
                            />

                            <small>Primer: 15, true, "tekst"</small>
                        </div>
                    </div>

                    <button className="primary-button">
                        <Save size={17} />
                        Ažuriraj atribut
                    </button>
                </form>

                <ErrorMessage error={updateError} />

                {updateResult !== null && (
                    <div className="query-info">
                        Broj ažuriranih redova: {updateResult.affectedRows}
                    </div>
                )}

                <QueryResults rows={updateResult?.rows ?? null} />
            </section>

            {/* 4. BRISANJE JSON ATRIBUTA */}

            <section className="panel">
                <h2>4. Brisanje pojedinačnog JSON atributa</h2>

                <p>
                    Operator - omogućava uklanjanje pojedinačnog atributa iz
                    JSONB dokumenta bez brisanja preostalih tehničkih podataka.
                </p>

                <pre className="sql-preview">{`UPDATE oprema
SET tehnickipodaci = tehnickipodaci - $3::TEXT
WHERE brojzapisnika = $1
AND vrstaopreme = $2
RETURNING *;`}</pre>

                <form onSubmit={deleteAttribute} noValidate>
                    <div className="query-grid">
                        <div className="query-field">
                            <label>Broj zapisnika</label>

                            <input
                                type="text"
                                value={deleteBrojZapisnika}
                                onChange={(event) =>
                                    setDeleteBrojZapisnika(event.target.value)
                                }
                            />
                        </div>

                        <div className="query-field">
                            <label>Vrsta opreme</label>

                            <input
                                type="text"
                                value={deleteVrstaOpreme}
                                onChange={(event) =>
                                    setDeleteVrstaOpreme(event.target.value)
                                }
                            />
                        </div>

                        <div className="query-field">
                            <label>JSON ključ</label>

                            <input
                                type="text"
                                value={deleteKljuc}
                                onChange={(event) =>
                                    setDeleteKljuc(event.target.value)
                                }
                            />
                        </div>
                    </div>

                    <button className="primary-button">
                        <Trash2 size={17} />
                        Ukloni atribut
                    </button>
                </form>

                <ErrorMessage error={deleteError} />

                {deleteResult !== null && (
                    <div className="query-info">
                        Broj obuhvaćenih redova: {deleteResult.affectedRows}
                    </div>
                )}

                <QueryResults rows={deleteResult?.rows ?? null} />
            </section>
        </div>
    );
}
