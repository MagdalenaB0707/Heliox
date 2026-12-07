import { useEffect, useState } from "react";
import { Play, RefreshCw } from "lucide-react";
import type { FormEvent } from "react";

import { apiRequest } from "../api/client";
import type { RecordData } from "../types";

import ErrorMessage from "../components/ErrorMessage";
import QueryResults from "../components/QueryResults";


const functionTests = [
    {
        id: "ukupna-cena",
        title: "Izračunavanje ukupne cene",
        description:
            "Ponovno izračunavanje ukupne cene profakture na osnovu stavki, cena usluga i PDV-a.",
        sql: "SELECT opt_izracunaj_ukupno($1);",
        parameter: "brojprofakture",
        label: "Broj profakture",
        initial: "9001"
    },
    {
        id: "poslednja-cena",
        title: "Izračunavanje poslednje cene",
        description:
            "Pronalaženje poslednje cene usluge prema najnovijem datumu važenja.",
        sql: "SELECT opt_osvezi_poslednju_cenu($1);",
        parameter: "nazivusluge",
        label: "Naziv usluge",
        initial: "Prilagodjenje mernog mesta"
    }
];

type FunctionTest = typeof functionTests[number];


function FunctionPanel({ test }: { test: FunctionTest }) {

    const [value, setValue] =
        useState(test.initial);

    const [result, setResult] =
        useState<RecordData[] | null>(null);

    const [error, setError] =
        useState<unknown>(null);

    const [loading, setLoading] =
        useState(false);


    async function execute(event: FormEvent) {

        event.preventDefault();

        setError(null);
        setResult(null);
        setLoading(true);

        try {

            const data = await apiRequest<RecordData[]>(
                `/functions/${test.id}`,
                {
                    method: "POST",
                    body: JSON.stringify({
                        [test.parameter]: value
                    })
                }
            );

            setResult(data);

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

                <div className="query-form">

                    <div className="query-field search-input">

                        <label>{test.label}</label>

                        <input
                            type="text"
                            value={value}
                            onChange={event =>
                                setValue(event.target.value)
                            }
                        />

                    </div>

                    <button
                        className="primary-button"
                        disabled={loading}
                    >

                        <Play size={17} />

                        {loading
                            ? "Izvršavanje..."
                            : "Izvrši funkciju"}

                    </button>

                </div>

            </form>

            <ErrorMessage error={error} />

            {result !== null && (

                <p className="query-info">
                    SQL funkcija je uspešno izvršena.
                </p>

            )}

            <QueryResults rows={result} />

        </section>
    );
}


export default function Functions() {

    const [functions, setFunctions] =
        useState<RecordData[] | null>(null);

    const [error, setError] =
        useState<unknown>(null);

    const [refresh, setRefresh] =
        useState(0);


    useEffect(() => {

        let active = true;

        apiRequest<RecordData[]>("/functions")
            .then(data => {
                if (active) {
                    setFunctions(data);
                    setError(null);
                }
            })
            .catch(err => {
                if (active) {
                    setError(err);
                }
            });

        return () => {
            active = false;
        };

    }, [refresh]);


    return (

        <div>

            <h1>Funkcije baze podataka</h1>

            <p className="subtitle">
                Pregled korisnički definisanih funkcija
                i izvršavanje funkcija sa parametrima
            </p>


            <section className="panel">

                <div className="toolbar">

                    <h2>Definisane funkcije</h2>

                    <button
                        className="secondary-button"
                        onClick={() =>
                            setRefresh(value => value + 1)
                        }
                    >

                        <RefreshCw size={17} />
                        Osveži

                    </button>

                </div>

                <p>
                    Nazivi, parametri i povratni tipovi
                    funkcija učitavaju se iz PostgreSQL
                    sistemskog kataloga.
                </p>

                <ErrorMessage error={error} />

                <QueryResults rows={functions} />

            </section>


            {functionTests.map(test => (

                <FunctionPanel
                    key={test.id}
                    test={test}
                />

            ))}


            <section className="panel">

                <h2>Triger funkcije</h2>

                <p>
                    Funkcije sa povratnim tipom trigger
                    ne pozivaju se direktno kao obične
                    SQL funkcije.
                </p>

                <p>
                    Njihovo izvršavanje automatski
                    pokreću odgovarajuće INSERT,
                    UPDATE i DELETE operacije nad
                    tabelama i pogledima.
                </p>

                <p>
                    Njihov rad može se demonstrirati
                    na stranici Tabele i pogledi.
                </p>

            </section>

        </div>
    );
}