import { Pool, types } from "pg";
import dotenv from "dotenv";

dotenv.config();

// DATE se vraca kao tekst, bez konverzije vremenske zone
types.setTypeParser(1082, (value) => value);

export const pool = new Pool({
    host: process.env.DB_HOST,
    port: Number(process.env.DB_PORT),
    database: process.env.DB_NAME,
    user: process.env.DB_USER,
    password: process.env.DB_PASSWORD
});