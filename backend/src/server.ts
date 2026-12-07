import express from "express";
import cors from "cors";

import { pool } from "./db";
import { handleError } from "./utils/errors";

import tablesRouter from "./routes/tables";
import jsonbRouter from "./routes/jsonb";
import searchRouter from "./routes/search";
import optimizationRouter from "./routes/optimization";
import functionsRouter from "./routes/functions";

const app = express();
const PORT = Number(process.env.PORT) || 3001;

app.use(cors({
    origin: "http://localhost:5173"
}));

app.use(express.json());


app.get("/", (req, res) => {
    res.json({
        message: "BP3 Backend radi!"
    });
});


app.get("/api/test", async (req, res) => {
    try {
        const result = await pool.query(`
            SELECT
                current_database() AS baza,
                current_user AS korisnik,
                version() AS verzija
        `);

        res.json(result.rows[0]);

    } catch (error) {
        handleError(res, error);
    }
});


// API rute

app.use("/api/tables", tablesRouter);
app.use("/api/jsonb", jsonbRouter);
app.use("/api/search", searchRouter);
app.use("/api/optimization", optimizationRouter);
app.use("/api/functions", functionsRouter);


app.listen(PORT, "127.0.0.1", () => {
    console.log(
        `Server radi na http://127.0.0.1:${PORT}`
    );
});