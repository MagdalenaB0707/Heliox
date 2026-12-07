import { useState } from "react";
import { Search as SearchIcon } from "lucide-react";
import type { FormEvent } from "react";

import { apiRequest } from "../api/client";
import type { RecordData } from "../types";

import ErrorMessage from "../components/ErrorMessage";
import QueryResults from "../components/QueryResults";

const examples = [
    "brojil:*",
    "dokumentacij:*",
    "solarna & elektrana",
    "brojil:* | dokumentacij:*",
    "!brojil:*"
];

export default function Search() {

    const [upit, setUpit] = useState("brojil:*");

    const [results, setResults] =
        useState<RecordData[] | null>(null);

    const [error, setError] = useState<unknown>(null);
    const [loading, setLoading] = useState(false);


    async function handleSearch(event: FormEvent) {

        event.preventDefault();

        setError(null);
        setResults(null);
        setLoading(true);

        try {

            const result = await apiRequest<RecordData[]>(
                `/search?q=${encodeURIComponent(upit)}`
            );

            setResults(result);

        } catch (err) {

            setError(err);

        } finally {

            setLoading(false);
        }
    }


    return (
        <div>

            <h1>Full-Text Search</h1>

            <p className="subtitle">
                Tekstualna pretraga zapisnika komisije
                korišćenjem PostgreSQL-a
            </p>


            <section className="panel">

                <h2>Pretraga zapisnika</h2>

                <p>
                    Pretraga se izvršava nad primedbama
                    i zaključcima zapisnika komisije,
                    korišćenjem atributa tekst_pretrage.
                    Rezultati se sortiraju prema relevantnosti.
                </p>

                <pre className="sql-preview">{`SELECT
    brojzapisnika,
    datumpregleda,
    primedbe,
    zakljucak,
    ts_rank(
        tekst_pretrage,
        to_tsquery('simple', $1)
    ) AS relevantnost
FROM zapisnik_komisije
WHERE tekst_pretrage @@
      to_tsquery('simple', $1)
ORDER BY relevantnost DESC, brojzapisnika;`}</pre>


                <form onSubmit={handleSearch} noValidate>

                    <div className="query-form">

                        <div className="query-field search-input">

                            <label>Izraz za pretragu</label>

                            <input
                                type="text"
                                value={upit}
                                onChange={event =>
                                    setUpit(event.target.value)
                                }
                            />

                        </div>

                        <button
                            className="primary-button"
                            disabled={loading}
                        >
                            <SearchIcon size={17} />

                            {loading
                                ? "Pretraživanje..."
                                : "Pretraži"}
                        </button>

                    </div>

                </form>


                <p className="example-label">
                    Primeri izraza:
                </p>

                <div className="example-buttons">

                    {examples.map(example => (

                        <button
                            key={example}
                            className="example-button"
                            onClick={() => setUpit(example)}
                        >
                            {example}
                        </button>

                    ))}

                </div>


                <ErrorMessage error={error} />

                <QueryResults rows={results} />

            </section>


            <section className="panel">

                <h2>Operatori tekstualne pretrage</h2>

                <div className="table-wrapper">

                    <table className="data-table">

                        <thead>
                            <tr>
                                <th>Operator</th>
                                <th>Značenje</th>
                                <th>Primer</th>
                            </tr>
                        </thead>

                        <tbody>

                            <tr>
                                <td>@@</td>
                                <td>Podudaranje dokumenta i upita</td>
                                <td>tsvector @@ tsquery</td>
                            </tr>

                            <tr>
                                <td>:*</td>
                                <td>Pretraga po prefiksu</td>
                                <td>brojil:*</td>
                            </tr>

                            <tr>
                                <td>&amp;</td>
                                <td>Logičko I</td>
                                <td>solarna &amp; elektrana</td>
                            </tr>

                            <tr>
                                <td>|</td>
                                <td>Logičko ILI</td>
                                <td>brojil:* | dokumentacij:*</td>
                            </tr>

                            <tr>
                                <td>!</td>
                                <td>Negacija</td>
                                <td>!brojil:*</td>
                            </tr>

                            <tr>
                                <td>&lt;-&gt;</td>
                                <td>Uzastopne lekseme</td>
                                <td>solarna &lt;-&gt; elektrana</td>
                            </tr>

                        </tbody>

                    </table>

                </div>

            </section>

        </div>
    );
}