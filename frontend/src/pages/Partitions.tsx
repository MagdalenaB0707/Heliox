import { useState } from "react";
import { Play, Database, RefreshCw } from "lucide-react";
import type { FormEvent } from "react";

import { apiRequest } from "../api/client";
import type { RecordData, TableResponse } from "../types";

import ErrorMessage from "../components/ErrorMessage";
import QueryResults from "../components/QueryResults";

import ExplainResult from "../components/ExplainResult";
import type { ExplainRow } from "../components/ExplainResult";


export default function Partitions() {

    // Horizontalno particionisanje

    const [partitions, setPartitions] =
        useState<RecordData[] | null>(null);

    const [partitionError, setPartitionError] =
        useState<unknown>(null);


    // Partition pruning

    const [od, setOd] =
        useState("2026-01-01");

    const [doDatuma, setDoDatuma] =
        useState("2027-01-01");

    const [plan, setPlan] =
        useState<ExplainRow[] | null>(null);

    const [planError, setPlanError] =
        useState<unknown>(null);


    // Vertikalno particionisanje

    const [osnovni, setOsnovni] =
        useState<TableResponse | null>(null);

    const [detalji, setDetalji] =
        useState<TableResponse | null>(null);

    const [pogled, setPogled] =
        useState<TableResponse | null>(null);

    const [verticalError, setVerticalError] =
        useState<unknown>(null);


    // 1. Prikaz fizickih particija

    async function loadPartitions() {

        setPartitionError(null);
        setPartitions(null);

        try {

            const result = await apiRequest<RecordData[]>(
                "/optimization/particije"
            );

            setPartitions(result);

        } catch (err) {

            setPartitionError(err);

        }
    }


    // 2. Partition pruning

    async function executePruning(event: FormEvent) {

        event.preventDefault();

        setPlan(null);
        setPlanError(null);

        try {

            const params = new URLSearchParams({
                od,
                do: doDatuma
            });

            const result = await apiRequest<ExplainRow[]>(
                `/optimization/partition-pruning?${params.toString()}`
            );

            setPlan(result);

        } catch (err) {

            setPlanError(err);

        }
    }


    // 3. Vertikalno particionisanje

    async function loadVertical() {

        setVerticalError(null);
        setOsnovni(null);
        setDetalji(null);
        setPogled(null);

        try {

            const [base, details, view] =
                await Promise.all([

                    apiRequest<TableResponse>(
                        "/tables/zapisnik_osnovni_opt"
                    ),

                    apiRequest<TableResponse>(
                        "/tables/zapisnik_detalji_opt"
                    ),

                    apiRequest<TableResponse>(
                        "/tables/zapisnik_pregled_opt"
                    )

                ]);

            setOsnovni(base);
            setDetalji(details);
            setPogled(view);

        } catch (err) {

            setVerticalError(err);

        }
    }


    return (

        <div>

            <h1>Particionisanje</h1>

            <p className="subtitle">
                Horizontalno i vertikalno particionisanje
                podataka u PostgreSQL-u
            </p>


            {/* HORIZONTALNO PARTICIONISANJE */}

            <section className="panel">

                <h2>1. Horizontalno particionisanje</h2>

                <p>
                    Profakture su raspoređene u fizičke
                    particije prema datumu izdavanja.
                    Sve particije imaju istu strukturu,
                    ali sadrže različite redove.
                </p>

                <div className="partition-parent">

                    <Database size={26} />

                    <strong>profaktura_part</strong>

                    <small>
                        PARTITION BY RANGE (datumizdavanja)
                    </small>

                </div>

                <div className="partition-grid">

                    {[2025, 2026, 2027].map(year => (

                        <div
                            className="partition-card"
                            key={year}
                        >

                            <Database size={24} />

                            <strong>
                                profaktura_{year}
                            </strong>

                            <small>
                                FROM {year}-01-01
                            </small>

                            <small>
                                TO {year + 1}-01-01
                            </small>

                        </div>

                    ))}

                </div>

                <pre className="sql-preview">{`SELECT
    tableoid::regclass::TEXT AS particija,
    brojprofakture,
    datumizdavanja,
    sifrakomitenta
FROM profaktura_part
ORDER BY datumizdavanja;`}</pre>

                <button
                    className="primary-button"
                    onClick={loadPartitions}
                >
                    <RefreshCw size={17} />
                    Prikaži raspored podataka
                </button>

                <ErrorMessage error={partitionError} />

                <QueryResults rows={partitions} />

            </section>


            {/* PARTITION PRUNING */}

            <section className="panel">

                <h2>2. Partition Pruning</h2>

                <p>
                    PostgreSQL na osnovu uslova pretrage
                    eliminiše particije koje ne mogu
                    sadržati tražene podatke.
                </p>

                <pre className="sql-preview">{`EXPLAIN (ANALYZE, BUFFERS)
SELECT *
FROM profaktura_part
WHERE datumizdavanja >= $1::DATE
AND datumizdavanja < $2::DATE;`}</pre>

                <form
                    onSubmit={executePruning}
                    noValidate
                >

                    <div className="query-grid">

                        <div className="query-field">

                            <label>Datum od</label>

                            <input
                                type="text"
                                value={od}
                                onChange={event =>
                                    setOd(event.target.value)
                                }
                            />

                        </div>

                        <div className="query-field">

                            <label>
                                Datum do (isključivo)
                            </label>

                            <input
                                type="text"
                                value={doDatuma}
                                onChange={event =>
                                    setDoDatuma(event.target.value)
                                }
                            />

                        </div>

                    </div>

                    <button className="primary-button">

                        <Play size={17} />
                        Izvrši EXPLAIN ANALYZE

                    </button>

                </form>

                <ErrorMessage error={planError} />

                <ExplainResult rows={plan} />

            </section>


            {/* VERTIKALNO PARTICIONISANJE */}

            <section className="panel">

                <h2>3. Vertikalno particionisanje</h2>

                <p>
                    Zapisnik je podeljen na dve tabele:
                    osnovne podatke i detaljne podatke.
                    Tabele su povezane atributom
                    brojzapisnika.
                </p>

                <div className="vertical-grid">

                    <div className="partition-card">

                        <Database size={24} />

                        <strong>
                            zapisnik_osnovni_opt
                        </strong>

                        <hr />

                        <span>brojzapisnika (PK)</span>
                        <span>datumzapisnika</span>
                        <span>datumpregleda</span>
                        <span>brojresenja</span>
                        <span>sifpo</span>

                    </div>

                    <div className="partition-card">

                        <Database size={24} />

                        <strong>
                            zapisnik_detalji_opt
                        </strong>

                        <hr />

                        <span>brojzapisnika (PK, FK)</span>
                        <span>primedbe</span>
                        <span>zakljucak</span>
                        <span>potvrdauskladjenosti</span>
                        <span>pogonskaspremnost</span>

                    </div>

                </div>

                <div className="partition-parent">

                    <strong>
                        zapisnik_pregled_opt
                    </strong>

                    <small>
                        VIEW + INSTEAD OF triger
                    </small>

                </div>

                <pre className="sql-preview">{`SELECT *
FROM zapisnik_osnovni_opt;

SELECT *
FROM zapisnik_detalji_opt;

SELECT *
FROM zapisnik_pregled_opt;`}</pre>

                <button
                    className="primary-button"
                    onClick={loadVertical}
                >

                    <RefreshCw size={17} />
                    Prikaži podatke

                </button>

                <ErrorMessage error={verticalError} />

                {osnovni !== null && (

                    <div className="partition-section">

                        <h3>Osnovni podaci</h3>

                        <small>
                            Ukupno redova: {osnovni.total}
                        </small>

                        <QueryResults rows={osnovni.rows} />

                    </div>

                )}

                {detalji !== null && (

                    <div className="partition-section">

                        <h3>Detaljni podaci</h3>

                        <small>
                            Ukupno redova: {detalji.total}
                        </small>

                        <QueryResults rows={detalji.rows} />

                    </div>

                )}

                {pogled !== null && (

                    <div className="partition-section">

                        <h3>Objedinjeni pogled</h3>

                        <small>
                            Ukupno redova: {pogled.total}
                        </small>

                        <QueryResults rows={pogled.rows} />

                    </div>

                )}

            </section>

        </div>
    );
}