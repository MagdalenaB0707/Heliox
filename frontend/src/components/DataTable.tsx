import { Pencil, Trash2, KeyRound } from "lucide-react";

import type {
    RecordData,
    TableMetadata
} from "../types";

type Props = {
    metadata: TableMetadata;
    rows: RecordData[];
    onEdit: (row: RecordData) => void;
    onDelete: (row: RecordData) => void;
};

function formatValue(value: unknown) {

    if (value === null) {
        return <span className="null-value">NULL</span>;
    }

    if (typeof value === "object") {
        return (
            <code className="json-value">
                {JSON.stringify(value)}
            </code>
        );
    }

    return String(value);
}

export default function DataTable({
    metadata,
    rows,
    onEdit,
    onDelete
}: Props) {

    return (
        <div className="table-wrapper">

            <table className="data-table">

                <thead>
                    <tr>
                        {metadata.columns.map(column => (
                            <th key={column.column_name}>

                                <div className="column-title">

                                    {metadata.primaryKeys.includes(
                                        column.column_name
                                    ) && (
                                        <KeyRound
                                            size={14}
                                            color="#c69c43"
                                        />
                                    )}

                                    {column.column_name}

                                </div>

                                <small>
                                    {column.data_type}
                                </small>

                            </th>
                        ))}

                        <th>Akcije</th>
                    </tr>
                </thead>

                <tbody>

                    {rows.map((row, index) => (
                        <tr key={index}>

                            {metadata.columns.map(column => (
                                <td key={column.column_name}>
                                    {formatValue(
                                        row[column.column_name]
                                    )}
                                </td>
                            ))}

                            <td>
                                <div className="row-actions">

                                    <button
                                        className="icon-button"
                                        title="Izmeni"
                                        onClick={() => onEdit(row)}
                                    >
                                        <Pencil size={17} />
                                    </button>

                                    <button
                                        className="icon-button danger"
                                        title="Obriši"
                                        onClick={() => onDelete(row)}
                                    >
                                        <Trash2 size={17} />
                                    </button>

                                </div>
                            </td>

                        </tr>
                    ))}

                    {rows.length === 0 && (
                        <tr>
                            <td colSpan={
                                metadata.columns.length + 1
                            }>
                                Nema podataka u tabeli.
                            </td>
                        </tr>
                    )}

                </tbody>

            </table>

        </div>
    );
}