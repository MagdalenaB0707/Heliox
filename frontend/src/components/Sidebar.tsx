import { NavLink } from "react-router-dom";

import {
    Sun,
    LayoutDashboard,
    Table2,
    Braces,
    Search,
    ChartBar,
    Layers,
    Settings,
    Database
} from "lucide-react";

const links = [
    { path: "/", label: "Početna", icon: LayoutDashboard },
    { path: "/tables", label: "Tabele i pogledi", icon: Table2 },
    { path: "/jsonb", label: "JSONB model", icon: Braces },
    { path: "/search", label: "Tekstualna pretraga", icon: Search },
    { path: "/optimization", label: "Indeksi", icon: ChartBar },
    { path: "/partitions", label: "Particionisanje", icon: Layers },
    { path: "/functions", label: "Funkcije", icon: Settings }
];

export default function Sidebar() {

    return (
        <aside className="sidebar">

            <div className="brand">
                <Sun size={32} />

                <div>
                    <h2>SolarIS</h2>
                    <span>BP3 projekat</span>
                </div>
            </div>

            <div className="menu-label">
                GLAVNI MENI
            </div>

            <nav>
                {links.map(({ path, label, icon: Icon }) => (
                    <NavLink
                        key={path}
                        to={path}
                        end={path === "/"}
                        className={({ isActive }) =>
                            isActive
                                ? "nav-link active"
                                : "nav-link"
                        }
                    >
                        <Icon size={20} />
                        {label}
                    </NavLink>
                ))}
            </nav>

            <div className="sidebar-footer">
                <Database size={18} />
                PostgreSQL · bp3_final
            </div>

        </aside>
    );
}