import { Router } from "express";
import { pool } from "../db";
import { handleError } from "../utils/errors";

const router = Router();


router.get("/", async (req, res) => {
    try {
        const upit = req.query.q ?? "";

        const result = await pool.query(`
            SELECT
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
            ORDER BY relevantnost DESC,
                     brojzapisnika
        `, [upit]);

        res.json(result.rows);

    } catch (error) {
        handleError(res, error);
    }
});

export default router;