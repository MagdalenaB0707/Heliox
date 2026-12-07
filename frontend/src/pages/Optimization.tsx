import { useEffect, useState } from "react";
import { Play } from "lucide-react";
import type { FormEvent } from "react";

import { apiRequest } from "../api/client";
import type { RecordData } from "../types";

import ErrorMessage from "../components/ErrorMessage";
import QueryResults from "../components/QueryResults";

import ExplainResult from "../components/ExplainResult";
import type { ExplainRow } from "../components/ExplainResult";


const indexTests = [

    {
        id: "btree",
        title: "B-tree indeks",
        description:
            "Pretraga profaktura prema intervalu datuma izdavanja.",
        sql: `EXPLAIN (ANALYZE, BUFFERS)
SELECT brojprofakture, datumizdavanja
FROM profaktura
WHERE datumizdavanja >= $1::DATE
AND datumizdavanja < $2::DATE;`,
        fields: [
            {
                name: "od",
                label: "Datum od",
                initial: "2026-01-01"
            },
            {
                name: "do",
                label: "Datum do (isključivo)",
                initial: "2026-04-01"
            }
        ]
    },

    {
        id: "hash",
        title: "Hash indeks",
        description:
            "Pretraga profaktura prema tačnoj šifri komitenta.",
        sql: `EXPLAIN (ANALYZE, BUFFERS)
SELECT brojprofakture, sifrakomitenta
FROM profaktura
WHERE sifrakomitenta = $1;`,
        fields: [
            {
                name: "komitent",
                label: "Šifra komitenta",
                initial: "30187327"
            }
        ]
    },

    {
        id: "gin-json",
        title: "GIN indeks – JSONB",
        description:
            "Pretraga JSON dokumenata operatorom sadržanosti.",
        sql: `EXPLAIN (ANALYZE, BUFFERS)
SELECT *
FROM oprema
WHERE tehnickipodaci @> $1::JSONB;`,
        fields: [
            {
                name: "kriterijum",
                label: "JSON kriterijum",
                initial: '{"broj_faza": 3}'
            }
        ]
    },

    {
        id: "gin-tekst",
        title: "GIN indeks – Full-Text Search",
        description:
            "Pretraga leksema u primedbama i zaključcima zapisnika.",
        sql: `EXPLAIN (ANALYZE, BUFFERS)
SELECT *
FROM zapisnik_komisije
WHERE tekst_pretrage @@
      to_tsquery('simple', $1);`,
        fields: [
            {
                name: "q",
                label: "Izraz za pretragu",
                initial: "brojil:*"
            }
        ]
    }

];

type IndexTest = typeof indexTests[number];


function IndexTestPanel({ test }: { test: IndexTest }) {

    const [values, setValues] = useState<
        Record<string, string>
    >(() => Object.fromEntries(
        test.fields.map(field => [
            field.name,
            field.initial
        ])
    ));

    const [forceIndex, setForceIndex] =
        useState(false);

    const [result, setResult] =
        useState<ExplainRow[] | null>(null);

    const [error, setError] =
        useState<unknown>(null);

    const [loading, setLoading] =
        useState(false);

    const [executedMode, setExecutedMode] =
        useState<boolean | null>(null);


    async function execute(event: FormEvent) {

        event.preventDefault();

        setError(null);
        setResult(null);
        setExecutedMode(null);
        setLoading(true);

        try {

            const params = new URLSearchParams({
                ...values,
                force: String(forceIndex)
            });

            const data = await apiRequest<ExplainRow[]>(
                `/optimization/${test.id}?${params.toString()}`
            );

            setResult(data);
            setExecutedMode(forceIndex);

        } catch (err) {

            setError(err);

        } finally {

            setLoading(false);

        }
    }


    return (

        <section className="panel">

            <h2>{test.title}</h2>

            <p>{test.description}</p>

            <pre className="sql-preview">
                {test.sql}
            </pre>

            <form onSubmit={execute} noValidate>

                <div className="query-grid">

                    {test.fields.map(field => (

                        <div
                            className="query-field"
                            key={field.name}
                        >

                            <label>{field.label}</label>

                            <input
                                type="text"
                                value={values[field.name]}
                                onChange={event =>
                                    setValues(previous => ({
                                        ...previous,
                                        [field.name]: event.target.value
                                    }))
                                }
                            />

                        </div>

                    ))}

                </div>

                <label className="checkbox-label">

                    <input
                        type="checkbox"
                        checked={forceIndex}
                        onChange={event =>
                            setForceIndex(event.target.checked)
                        }
                    />

                    Obeshrabri sekvencijalno skeniranje

                </label>

                {forceIndex && (

                    <pre className="sql-preview">
                        SET LOCAL enable_seqscan = OFF;
                    </pre>

                )}

                <button
                    className="primary-button"
                    disabled={loading}
                >

                    <Play size={17} />

                    {loading
                        ? "Izvršavanje..."
                        : "Izvrši EXPLAIN ANALYZE"}

                </button>

            </form>

            <ErrorMessage error={error} />

            {executedMode !== null && (

                <p className="query-info">

                    {executedMode
                        ? "Demonstracioni plan: enable_seqscan = OFF"
                        : "Plan koji PostgreSQL samostalno bira"}

                </p>

            )}

            <ExplainResult rows={result} />

        </section>
    );
}


export default function Optimization() {

    const [indexes, setIndexes] =
        useState<RecordData[] | null>(null);

    const [error, setError] =
        useState<unknown>(null);

    useEffect(() => {

        apiRequest<RecordData[]>("/optimization/indeksi")
            .then(setIndexes)
            .catch(setError);

    }, []);


    return (

        <div>

            <h1>Fizička optimizacija</h1>

            <p className="subtitle">
                Analiza B-tree, Hash i GIN indeksa
                korišćenjem EXPLAIN ANALYZE i BUFFERS
            </p>


            <section className="panel">

                <h2>Kreirani indeksi</h2>

                <p>
                    Definicije dodatnih indeksa
                    preuzete iz PostgreSQL sistemskog kataloga.
                </p>

                <ErrorMessage error={error} />

                <QueryResults rows={indexes} />

            </section>


            {indexTests.map(test => (

                <IndexTestPanel
                    key={test.id}
                    test={test}
                />

            ))}

        </div>
    );
}