import { Router } from "express";
import { pool } from "../db";
import { handleError } from "../utils/errors";

const router = Router();


// Zajednicka funkcija za EXPLAIN ANALYZE

async function executeExplain(
    sql: string,
    parameters: unknown[],
    forceIndex: boolean
) {

    const client = await pool.connect();

    try {

        await client.query("BEGIN");

        if (forceIndex) {
            await client.query(
                "SET LOCAL enable_seqscan = OFF"
            );
        }

        const result = await client.query(
            `EXPLAIN (ANALYZE, BUFFERS) ${sql}`,
            parameters
        );

        await client.query("COMMIT");

        return result.rows;

    } catch (error) {

        await client.query("ROLLBACK");
        throw error;

    } finally {

        client.release();

    }
}


// B-TREE indeks

router.get("/btree", async (req, res) => {
    try {

        const od = req.query.od ?? "2026-01-01";
        const doDatuma = req.query.do ?? "2026-04-01";
        const forceIndex = req.query.force === "true";

        const result = await executeExplain(`
            SELECT brojprofakture, datumizdavanja
            FROM profaktura
            WHERE datumizdavanja >= $1::DATE
              AND datumizdavanja < $2::DATE
        `, [od, doDatuma], forceIndex);

        res.json(result);

    } catch (error) {
        handleError(res, error);
    }
});


// HASH indeks

router.get("/hash", async (req, res) => {
    try {

        const komitent = req.query.komitent ?? "30187327";
        const forceIndex = req.query.force === "true";

        const result = await executeExplain(`
            SELECT brojprofakture, sifrakomitenta
            FROM profaktura
            WHERE sifrakomitenta = $1
        `, [komitent], forceIndex);

        res.json(result);

    } catch (error) {
        handleError(res, error);
    }
});


// GIN indeks - JSONB

router.get("/gin-json", async (req, res) => {
    try {

        const kriterijum =
            req.query.kriterijum ?? '{"broj_faza": 3}';

        const forceIndex = req.query.force === "true";

        const result = await executeExplain(`
            SELECT *
            FROM oprema
            WHERE tehnickipodaci @> $1::JSONB
        `, [kriterijum], forceIndex);

        res.json(result);

    } catch (error) {
        handleError(res, error);
    }
});


// GIN indeks - Full-Text Search

router.get("/gin-tekst", async (req, res) => {
    try {

        const upit = req.query.q ?? "brojil:*";
        const forceIndex = req.query.force === "true";

        const result = await executeExplain(`
            SELECT *
            FROM zapisnik_komisije
            WHERE tekst_pretrage @@
                  to_tsquery('simple', $1)
        `, [upit], forceIndex);

        res.json(result);

    } catch (error) {
        handleError(res, error);
    }
});


// Prikaz fizickih particija

router.get("/particije", async (req, res) => {
    try {

        const result = await pool.query(`
            SELECT
                tableoid::regclass::TEXT AS particija,
                brojprofakture,
                datumizdavanja,
                sifrakomitenta
            FROM profaktura_part
            ORDER BY datumizdavanja
        `);

        res.json(result.rows);

    } catch (error) {
        handleError(res, error);
    }
});


// Partition pruning

router.get("/partition-pruning", async (req, res) => {
    try {

        const od = req.query.od ?? "2026-01-01";
        const doDatuma = req.query.do ?? "2027-01-01";

        const result = await executeExplain(`
            SELECT *
            FROM profaktura_part
            WHERE datumizdavanja >= $1::DATE
              AND datumizdavanja < $2::DATE
        `, [od, doDatuma], false);

        res.json(result);

    } catch (error) {
        handleError(res, error);
    }
});


// Prikaz dodatnih indeksa

router.get("/indeksi", async (req, res) => {
    try {

        const result = await pool.query(`
            SELECT
                tablename,
                indexname,
                indexdef
            FROM pg_indexes
            WHERE schemaname = 'public'
              AND indexname IN (
                  'idx_profaktura_datum',
                  'idx_profaktura_komitent_hash',
                  'idx_oprema_json',
                  'idx_zapisnik_tekst'
              )
            ORDER BY tablename, indexname
        `);

        res.json(result.rows);

    } catch (error) {
        handleError(res, error);
    }
});

export default router;