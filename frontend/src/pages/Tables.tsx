import { useEffect, useState } from "react";

import {
    Plus,
    RefreshCw,
    ChevronLeft,
    ChevronRight,
    Table2,
} from "lucide-react";

import { apiRequest } from "../api/client";

import DataTable from "../components/DataTable";
import RecordForm from "../components/RecordForm";
import ErrorMessage from "../components/ErrorMessage";
import SuccessMessage from "../components/SuccessMessage";
import type { CrudResponse } from "../types";

import type {
    TableInfo,
    TableMetadata,
    RecordData,
    TableResponse,
} from "../types";

function TableWorkspace({ table }: { table: string }) {
    const [metadata, setMetadata] = useState<TableMetadata | null>(null);

    const [result, setResult] = useState<TableResponse | null>(null);

    const [page, setPage] = useState(1);
    const [refresh, setRefresh] = useState(0);

    const [loading, setLoading] = useState(true);
    const [error, setError] = useState<unknown>(null);

    const [formOpen, setFormOpen] = useState(false);

    const [editingRecord, setEditingRecord] = useState<RecordData | null>(null);

    const [feedback, setFeedback] = useState<{
        message: string;
        affectedRows: number;
    } | null>(null);

    // Ucitavanje metapodataka

    useEffect(() => {
        let active = true;

        apiRequest<TableMetadata>(`/tables/${table}/metadata`)
            .then((data) => {
                if (active) setMetadata(data);
            })
            .catch((err) => {
                if (active) setError(err);
            });

        return () => {
            active = false;
        };
    }, [table]);

    // Ucitavanje redova

    useEffect(() => {
        let active = true;

        async function loadRows() {
            setLoading(true);
            setError(null);

            try {
                const data = await apiRequest<TableResponse>(
                    `/tables/${table}?page=${page}`,
                );

                if (active) {
                    setResult(data);
                }
            } catch (err) {
                if (active) {
                    setError(err);
                }
            } finally {
                if (active) {
                    setLoading(false);
                }
            }
        }

        loadRows();

        return () => {
            active = false;
        };
    }, [table, page, refresh]);

    function getKeys(row: RecordData): RecordData {
        const keys: RecordData = {};

        for (const key of metadata?.primaryKeys ?? []) {
            keys[key] = row[key];
        }

        return keys;
    }

    // Otvaranje forme za unos

    function openInsert() {
        setEditingRecord(null);
        setFormOpen(true);
    }

    // Otvaranje forme za izmenu

    function openEdit(row: RecordData) {
        setEditingRecord(row);
        setFormOpen(true);
    }

    // INSERT ili UPDATE

    async function saveRecord(data: RecordData) {
        setFeedback(null);

        const isEdit = editingRecord !== null;

        let response: CrudResponse;

        if (editingRecord !== null) {
            response = await apiRequest<CrudResponse>(`/tables/${table}`, {
                method: "PUT",
                body: JSON.stringify({
                    keys: getKeys(editingRecord),
                    data,
                }),
            });
        } else {
            response = await apiRequest<CrudResponse>(`/tables/${table}`, {
                method: "POST",
                body: JSON.stringify({ data }),
            });
        }

        setFeedback({
            message:
                response.affectedRows === 0
                    ? "Nijedan red nije obuhvaćen naredbom."
                    : isEdit
                      ? "Podatak je uspešno izmenjen."
                      : "Podatak je uspešno unet.",
            affectedRows: response.affectedRows,
        });

        setFormOpen(false);
        setEditingRecord(null);
        setRefresh((value) => value + 1);
    }

    // DELETE

    async function deleteRecord(row: RecordData) {
        const confirmed = window.confirm(
            "Da li želiš da obrišeš izabrani zapis?",
        );

        if (!confirmed) return;

        setError(null);
        setFeedback(null);

        try {
            const response = await apiRequest<CrudResponse>(
                `/tables/${table}`,
                {
                    method: "DELETE",
                    body: JSON.stringify({
                        keys: getKeys(row),
                    }),
                },
            );

            setFeedback({
                message:
                    response.affectedRows > 0
                        ? "Podatak je uspešno obrisan."
                        : "Nijedan red nije obrisan.",
                affectedRows: response.affectedRows,
            });

            if (
                response.affectedRows > 0 &&
                result?.rows.length === 1 &&
                page > 1
            ) {
                setPage((value) => value - 1);
            } else {
                setRefresh((value) => value + 1);
            }
        } catch (err) {
            setError(err);
        }
    }

    const totalPages = Math.max(
        1,
        Math.ceil((result?.total ?? 0) / (result?.limit ?? 50)),
    );

    return (
        <>
            <div className="panel">
                <div className="toolbar">
                    <div className="table-heading">
                        <Table2 size={22} />
                        <h2>{table}</h2>
                    </div>

                    <div className="toolbar-actions">
                        <button
                            className="secondary-button"
                            onClick={() => setRefresh((value) => value + 1)}
                        >
                            <RefreshCw size={17} />
                            Osveži
                        </button>

                        <button
                            className="primary-button"
                            onClick={openInsert}
                            disabled={!metadata}
                        >
                            <Plus size={18} />
                            Novi zapis
                        </button>
                    </div>
                </div>

                <ErrorMessage error={error} />

                {feedback && (
                    <SuccessMessage
                        message={feedback.message}
                        affectedRows={feedback.affectedRows}
                        onClose={() => setFeedback(null)}
                    />
                )}

                {loading && <p>Učitavanje podataka...</p>}

                {!loading && metadata && result && (
                    <>
                        <DataTable
                            metadata={metadata}
                            rows={result.rows}
                            onEdit={openEdit}
                            onDelete={deleteRecord}
                        />

                        <div className="pagination">
                            <span>Ukupno zapisa: {result.total}</span>

                            <div className="pagination-buttons">
                                <button
                                    className="secondary-button"
                                    disabled={page <= 1}
                                    onClick={() =>
                                        setPage((value) => value - 1)
                                    }
                                >
                                    <ChevronLeft size={18} />
                                </button>

                                <span>
                                    {page} / {totalPages}
                                </span>

                                <button
                                    className="secondary-button"
                                    disabled={page >= totalPages}
                                    onClick={() =>
                                        setPage((value) => value + 1)
                                    }
                                >
                                    <ChevronRight size={18} />
                                </button>
                            </div>
                        </div>
                    </>
                )}
            </div>

            {formOpen && metadata && (
                <RecordForm
                    metadata={metadata}
                    record={editingRecord}
                    onSave={saveRecord}
                    onClose={() => setFormOpen(false)}
                />
            )}
        </>
    );
}

export default function Tables() {
    const [tables, setTables] = useState<TableInfo[]>([]);
    const [selectedTable, setSelectedTable] = useState("");
    const [error, setError] = useState<unknown>(null);

    useEffect(() => {
        let active = true;

        apiRequest<TableInfo[]>("/tables")
            .then((data) => {
                if (!active) return;

                setTables(data);

                if (data.length > 0) {
                    setSelectedTable(data[0].table_name);
                }
            })
            .catch((err) => {
                if (active) setError(err);
            });

        return () => {
            active = false;
        };
    }, []);

    return (
        <div>
            <h1>Tabele i pogledi</h1>

            <p className="subtitle">
                Pregled, unos, izmena i brisanje podataka
            </p>

            <ErrorMessage error={error} />


            <div className="panel">
                <label className="select-label">
                    Izaberi tabelu ili pogled
                </label>

                <select
                    className="table-select"
                    value={selectedTable}
                    onChange={(event) => setSelectedTable(event.target.value)}
                >
                    <optgroup label="Tabele">
                        {tables
                            .filter((t) => t.table_type === "BASE TABLE")
                            .map((table) => (
                                <option
                                    key={table.table_name}
                                    value={table.table_name}
                                >
                                    {table.table_name}
                                </option>
                            ))}
                    </optgroup>

                    <optgroup label="Pogledi">
                        {tables
                            .filter((t) => t.table_type === "VIEW")
                            .map((table) => (
                                <option
                                    key={table.table_name}
                                    value={table.table_name}
                                >
                                    {table.table_name}
                                </option>
                            ))}
                    </optgroup>
                </select>
            </div>

            {selectedTable && (
                <TableWorkspace key={selectedTable} table={selectedTable} />
            )}
        </div>
    );
}
