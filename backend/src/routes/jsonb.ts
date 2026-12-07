import { Router } from "express";
import { pool } from "../db";
import { handleError } from "../utils/errors";

const router = Router();

// Hibridni upit - pretraga invertera prema snazi

router.get("/inverteri", async (req, res) => {
    try {
        const snaga = req.query.snaga ?? "5";

        const result = await pool.query(
            `
            SELECT
                z.brojzapisnika,
                z.datumpregleda,
                o.vrstaopreme,
                o.proizvodjac,
                o.model,
                o.tehnickipodaci ->> 'snaga_kW' AS snaga_kw,
                o.tehnickipodaci ->> 'broj_faza' AS broj_faza
            FROM zapisnik_komisije z
            JOIN oprema o
                ON z.brojzapisnika = o.brojzapisnika
            WHERE o.vrstaopreme = 'Inverter'
              AND (o.tehnickipodaci ->> 'snaga_kW')::NUMERIC
                  > $1::NUMERIC
        `,
            [snaga],
        );

        res.json(result.rows);
    } catch (error) {
        handleError(res, error);
    }
});

// Pretraga JSON dokumenata operatorom @>

router.post("/pretraga", async (req, res) => {
    try {
        const { kriterijum } = req.body;

        const result = await pool.query(
            `
            SELECT *
            FROM oprema
            WHERE tehnickipodaci @> $1::JSONB
        `,
            [kriterijum],
        );

        res.json(result.rows);
    } catch (error) {
        handleError(res, error);
    }
});

// Izmena pojedinacnog JSON atributa

router.put("/atribut", async (req, res) => {
    try {
        const { brojzapisnika, vrstaopreme, kljuc, vrednost } = req.body;

        const result = await pool.query(
            `
            UPDATE oprema
            SET tehnickipodaci = jsonb_set(
                tehnickipodaci,
                ARRAY[$3::TEXT],
                $4::JSONB,
                TRUE
            )
            WHERE brojzapisnika = $1
              AND vrstaopreme = $2
            RETURNING *
        `,
            [brojzapisnika, vrstaopreme, kljuc, vrednost],
        );

        res.json({
            affectedRows: result.rowCount,
            rows: result.rows,
        });
    } catch (error) {
        handleError(res, error);
    }
});

// Brisanje pojedinacnog JSON atributa

router.delete("/atribut", async (req, res) => {
    try {
        const { brojzapisnika, vrstaopreme, kljuc } = req.body;

        const result = await pool.query(
            `
            UPDATE oprema
            SET tehnickipodaci =
                tehnickipodaci - $3::TEXT
            WHERE brojzapisnika = $1
              AND vrstaopreme = $2
            RETURNING *
        `,
            [brojzapisnika, vrstaopreme, kljuc],
        );

        res.json({
            affectedRows: result.rowCount,
            rows: result.rows,
        });
    } catch (error) {
        handleError(res, error);
    }
});

export default router;
