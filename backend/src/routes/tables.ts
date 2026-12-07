import { Router } from "express";
import { pool } from "../db";
import { handleError } from "../utils/errors";

const router = Router();


// Bezbedno formatiranje SQL identifikatora

function quoteIdentifier(name: string): string {
    return '"' + name.replace(/"/g, '""') + '"';
}


// Provera da li tabela ili pogled postoji

async function getTableName(table: string) {
    const result = await pool.query(`
        SELECT table_name
        FROM information_schema.tables
        WHERE table_schema = 'public'
          AND table_name = $1
    `, [table]);

    if (result.rowCount === 0) {
        throw new Error("Tabela ili pogled ne postoji.");
    }

    return '"public".' + quoteIdentifier(table);
}


// Ucitavanje primarnih kljuceva

async function getPrimaryKeys(table: string) {

    // Pogled nema fizicki primarni kljuc
    if (table === "zapisnik_pregled_opt") {
        return ["brojzapisnika"];
    }

    const result = await pool.query(`
        SELECT kcu.column_name
        FROM information_schema.table_constraints tc
        JOIN information_schema.key_column_usage kcu
          ON tc.constraint_name = kcu.constraint_name
          AND tc.table_schema = kcu.table_schema
          AND tc.table_name = kcu.table_name
        WHERE tc.constraint_type = 'PRIMARY KEY'
          AND tc.table_schema = 'public'
          AND tc.table_name = $1
        ORDER BY kcu.ordinal_position
    `, [table]);

    return result.rows.map(row => row.column_name);
}


// =====================================================
// 1. PRIKAZ SVIH TABELA I POGLEDA
// =====================================================

router.get("/", async (req, res) => {
    try {
        const result = await pool.query(`
            SELECT table_name, table_type
            FROM information_schema.tables
            WHERE table_schema = 'public'
              AND table_type IN ('BASE TABLE', 'VIEW')
            ORDER BY table_name
        `);

        res.json(result.rows);

    } catch (error) {
        handleError(res, error);
    }
});


// =====================================================
// 2. PRIKAZ STRUKTURE TABELE
// =====================================================

router.get("/:table/metadata", async (req, res) => {
    try {
        const table = req.params.table;

        await getTableName(table);

        const columns = await pool.query(`
            SELECT
                column_name,
                data_type,
                udt_name,
                is_nullable,
                column_default,
                is_generated,
                character_maximum_length
            FROM information_schema.columns
            WHERE table_schema = 'public'
              AND table_name = $1
            ORDER BY ordinal_position
        `, [table]);

        const primaryKeys = await getPrimaryKeys(table);

        res.json({
            table,
            columns: columns.rows,
            primaryKeys
        });

    } catch (error) {
        handleError(res, error);
    }
});


// =====================================================
// 3. SELECT - PRIKAZ PODATAKA
// =====================================================

router.get("/:table", async (req, res) => {
    try {
        const table = req.params.table;

        const tableName = await getTableName(table);
        const primaryKeys = await getPrimaryKeys(table);

        const orderBy = primaryKeys.length > 0
            ? " ORDER BY " +
              primaryKeys.map(quoteIdentifier).join(", ")
            : "";

        const page = Math.max(
            1, Number(req.query.page) || 1
        );

        const limit = 50;
        const offset = (page - 1) * limit;

        const result = await pool.query(
            `SELECT * FROM ${tableName}
             ${orderBy}
             LIMIT $1 OFFSET $2`,
            [limit, offset]
        );

        const count = await pool.query(
            `SELECT COUNT(*) AS total FROM ${tableName}`
        );

        res.json({
            rows: result.rows,
            total: Number(count.rows[0].total),
            page,
            limit
        });

    } catch (error) {
        handleError(res, error);
    }
});


// =====================================================
// 4. INSERT - UNOS PODATAKA
// =====================================================

router.post("/:table", async (req, res) => {
    try {
        const tableName = await getTableName(
            req.params.table
        );

        const data = req.body.data;

        const columns = Object.keys(data);
        const values = Object.values(data);

        let sql: string;

        if (columns.length === 0) {
            sql = `
                INSERT INTO ${tableName}
                DEFAULT VALUES
                RETURNING *
            `;
        } else {
            const columnNames = columns
                .map(quoteIdentifier)
                .join(", ");

            const placeholders = values
                .map((_, i) => `$${i + 1}`)
                .join(", ");

            sql = `
                INSERT INTO ${tableName}
                (${columnNames})
                VALUES (${placeholders})
                RETURNING *
            `;
        }

        const result = await pool.query(sql, values);

        res.status(201).json({
            message: "Podatak je uspesno unet.",
            rows: result.rows
        });

    } catch (error) {
        handleError(res, error);
    }
});


// =====================================================
// 5. UPDATE - IZMENA PODATAKA
// =====================================================

router.put("/:table", async (req, res) => {
    try {
        const table = req.params.table;
        const tableName = await getTableName(table);

        const primaryKeys = await getPrimaryKeys(table);

        const { keys, data } = req.body;

        if (
            primaryKeys.length === 0 ||
            !keys ||
            primaryKeys.some(key => keys[key] == null)
        ) {
            throw new Error(
                "Nedostaje identifikator reda."
            );
        }

        const columns = Object.keys(data);
        const values = Object.values(data);

        if (columns.length === 0) {
            throw new Error(
                "Nisu prosledjene kolone za izmenu."
            );
        }

        const setClause = columns.map(
            (column, i) =>
                `${quoteIdentifier(column)} = $${i + 1}`
        ).join(", ");

        const whereClause = primaryKeys.map(
            (column, i) =>
                `${quoteIdentifier(column)} = $${values.length + i + 1}`
        ).join(" AND ");

        const keyValues = primaryKeys.map(
            key => keys[key]
        );

        const sql = `
            UPDATE ${tableName}
            SET ${setClause}
            WHERE ${whereClause}
            RETURNING *
        `;

        const result = await pool.query(
            sql,
            [...values, ...keyValues]
        );

        res.json({
            message: "SQL naredba je izvrsena.",
            affectedRows: result.rowCount,
            rows: result.rows
        });

    } catch (error) {
        handleError(res, error);
    }
});


// =====================================================
// 6. DELETE - BRISANJE PODATAKA
// =====================================================

router.delete("/:table", async (req, res) => {
    try {
        const table = req.params.table;
        const tableName = await getTableName(table);

        const primaryKeys = await getPrimaryKeys(table);
        const { keys } = req.body;

        if (
            primaryKeys.length === 0 ||
            !keys ||
            primaryKeys.some(key => keys[key] == null)
        ) {
            throw new Error(
                "Nedostaje identifikator reda."
            );
        }

        const whereClause = primaryKeys.map(
            (column, i) =>
                `${quoteIdentifier(column)} = $${i + 1}`
        ).join(" AND ");

        const values = primaryKeys.map(
            key => keys[key]
        );

        const result = await pool.query(
            `DELETE FROM ${tableName}
             WHERE ${whereClause}
             RETURNING *`,
            values
        );

        res.json({
            message: "SQL naredba je izvrsena.",
            affectedRows: result.rowCount,
            rows: result.rows
        });

    } catch (error) {
        handleError(res, error);
    }
});

export default router;