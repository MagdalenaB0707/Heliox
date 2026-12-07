import { useEffect, useState } from "react";

import {
    Database,
    Table2,
    Eye,
    Settings
} from "lucide-react";

import { apiRequest } from "../api/client";
import ErrorMessage from "../components/ErrorMessage";

type DatabaseInfo = {
    baza: string;
    korisnik: string;
    verzija: string;
};

type TableInfo = {
    table_name: string;
    table_type: string;
};

export default function Home() {

    const [db, setDb] = useState<DatabaseInfo | null>(null);
    const [tables, setTables] = useState<TableInfo[]>([]);
    const [functions, setFunctions] = useState(0);
    const [error, setError] = useState<unknown>(null);

    useEffect(() => {

        async function loadData() {
            try {
                const database =
                    await apiRequest<DatabaseInfo>("/test");

                const structures =
                    await apiRequest<TableInfo[]>("/tables");

                const databaseFunctions =
                    await apiRequest<unknown[]>("/functions");

                setDb(database);
                setTables(structures);
                setFunctions(databaseFunctions.length);

            } catch (err) {
                setError(err);
            }
        }

        loadData();

    }, []);

    const tableCount = tables.filter(
        t => t.table_type === "BASE TABLE"
    ).length;

    const viewCount = tables.filter(
        t => t.table_type === "VIEW"
    ).length;

    return (
        <div>

            <h1>Kontrolna tabla</h1>

            <p className="subtitle">
                Sistem za evidenciju kupaca-proizvođača
                električne energije
            </p>

            <ErrorMessage error={error} />

            <div className="stats-grid">

                <div className="stat-card">
                    <Database size={26} />
                    <p>Baza podataka</p>
                    <h2>{db?.baza ?? "—"}</h2>
                </div>

                <div className="stat-card">
                    <Table2 size={26} />
                    <p>Tabele</p>
                    <h2>{tableCount}</h2>
                </div>

                <div className="stat-card">
                    <Eye size={26} />
                    <p>Pogledi</p>
                    <h2>{viewCount}</h2>
                </div>

                <div className="stat-card">
                    <Settings size={26} />
                    <p>Funkcije</p>
                    <h2>{functions}</h2>
                </div>

            </div>

            <div className="panel">

                <h2>Informacije o sistemu</h2>

                <p>
                    <strong>Status: </strong>
                    {db
                        ? "Uspešna konekcija sa bazom"
                        : error
                            ? "Greška pri povezivanju"
                            : "Povezivanje..."}
                </p>

                <p>
                    <strong>SUBP: </strong>
                    PostgreSQL
                </p>

                <p>
                    <strong>Korisnik: </strong>
                    {db?.korisnik}
                </p>

                <p>
                    <strong>Verzija: </strong>
                    {db?.verzija}
                </p>

                <p>
                    <strong>Pristup bazi: </strong>
                    Direktne parametrizovane SQL naredbe,
                    bez ORM-a.
                </p>

            </div>

            <div className="panel">

                <h2>Implementirane tehnike</h2>

                <div className="techniques">
                    <span>Pre-joining</span>
                    <span>Short-circuit keys</span>
                    <span>Storing Derivable Values</span>
                    <span>Repeating Single Detail with Master</span>
                    <span>B-tree</span>
                    <span>Hash</span>
                    <span>GIN</span>
                    <span>Horizontalno particionisanje</span>
                    <span>Vertikalno particionisanje</span>
                    <span>JSONB</span>
                    <span>Full-Text Search</span>
                    <span>INSTEAD OF trigeri</span>
                </div>

            </div>

        </div>
    );
}