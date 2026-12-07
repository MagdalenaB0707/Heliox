import {
    BrowserRouter,
    Routes,
    Route
} from "react-router-dom";

import Sidebar from "./components/Sidebar";
import Home from "./pages/Home";
import Tables from "./pages/Tables";
import Jsonb from "./pages/Jsonb";
import Search from "./pages/Search";
import Optimization from "./pages/Optimization";
import Partitions from "./pages/Partitions";

import "./App.css";

function Placeholder({ title }: { title: string }) {
    return (
        <div className="panel">
            <h1>{title}</h1>
            <p>Stranica je u pripremi.</p>
        </div>
    );
}

export default function App() {

    return (
        <BrowserRouter>

            <div className="app-layout">

                <Sidebar />

                <main className="main-content">

                    <Routes>

                        <Route
                            path="/"
                            element={<Home />}
                        />

                        <Route
                            path="/tables"
                            element={<Tables />}
                        />

                        <Route
                            path="/jsonb"
                            element={<Jsonb />}
                        />

                        <Route
                            path="/search"
                            element={<Search />}
                        />

                        <Route
                            path="/optimization"
                            element={<Optimization />}
                        />

                        <Route
                            path="/partitions"
                            element={<Partitions />}
                        />

                        <Route
                            path="/functions"
                            element={<Placeholder title="Funkcije" />}
                        />

                    </Routes>

                </main>

            </div>

        </BrowserRouter>
    );
}