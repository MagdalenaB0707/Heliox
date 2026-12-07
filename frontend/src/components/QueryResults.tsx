import type { RecordData } from "../types";

type Props = {
    rows: RecordData[] | null;
};

export default function QueryResults({ rows }: Props) {

    if (rows === null) {
        return null;
    }

    if (rows.length === 0) {
        return (
            <p className="query-info">
                Nema rezultata za zadati upit.
            </p>
        );
    }

    const columns = Object.keys(rows[0]);

    return (
        <div className="query-results">

            <p className="query-info">
                Broj rezultata: {rows.length}
            </p>

            <div className="table-wrapper">

                <table className="data-table">

                    <thead>
                        <tr>
                            {columns.map(column => (
                                <th key={column}>
                                    {column}
                                </th>
                            ))}
                        </tr>
                    </thead>

                    <tbody>

                        {rows.map((row, index) => (

                            <tr key={index}>

                                {columns.map(column => (

                                    <td key={column}>

                                        {row[column] === null ? (

                                            <span className="null-value">
                                                NULL
                                            </span>

                                        ) : typeof row[column] === "object" ? (

                                            <code className="json-value">
                                                {JSON.stringify(
                                                    row[column],
                                                    null,
                                                    2
                                                )}
                                            </code>

                                        ) : (

                                            String(row[column])

                                        )}

                                    </td>

                                ))}

                            </tr>

                        ))}

                    </tbody>

                </table>

            </div>

        </div>
    );
}