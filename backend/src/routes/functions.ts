import { Router } from "express";
import { pool } from "../db";
import { handleError } from "../utils/errors";

const router = Router();


// Poziv funkcije za izracunavanje ukupne cene

router.post("/ukupna-cena", async (req, res) => {
    try {
        const { brojprofakture } = req.body;

        await pool.query(`
            SELECT opt_izracunaj_ukupno($1)
        `, [brojprofakture]);

        const result = await pool.query(`
            SELECT brojprofakture, ukupnacena
            FROM profaktura
            WHERE brojprofakture = $1
        `, [brojprofakture]);

        res.json(result.rows);

    } catch (error) {
        handleError(res, error);
    }
});


// Poziv funkcije za osvezavanje poslednje cene

router.post("/poslednja-cena", async (req, res) => {
    try {
        const { nazivusluge } = req.body;

        await pool.query(`
            SELECT opt_osvezi_poslednju_cenu($1)
        `, [nazivusluge]);

        const result = await pool.query(`
            SELECT nazivusluge, poslednjacena
            FROM usluga_opt
            WHERE nazivusluge = $1
        `, [nazivusluge]);

        res.json(result.rows);

    } catch (error) {
        handleError(res, error);
    }
});


// Prikaz korisnicki definisanih funkcija

router.get("/", async (req, res) => {
    try {
        const result = await pool.query(`
            SELECT
                proname AS naziv,
                pg_get_function_arguments(oid) AS argumenti,
                pg_get_function_result(oid) AS povratni_tip
            FROM pg_proc
            WHERE pronamespace = 'public'::regnamespace
            ORDER BY proname
        `);

        res.json(result.rows);

    } catch (error) {
        handleError(res, error);
    }
});

export default router;