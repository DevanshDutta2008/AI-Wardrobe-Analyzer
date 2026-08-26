import { Pool, type PoolClient } from "pg";
import { readFile, readdir } from "node:fs/promises";
import path from "node:path";
import { config } from "./config.js";

export const pool = new Pool({ connectionString: config.databaseUrl });

export async function migrate(): Promise<void> {
  await pool.query("CREATE TABLE IF NOT EXISTS schema_migrations (id TEXT PRIMARY KEY, applied_at TIMESTAMPTZ NOT NULL DEFAULT NOW())");
  const applied = new Set((await pool.query<{ id: string }>("SELECT id FROM schema_migrations")).rows.map((row) => row.id));
  const filenames = (await readdir(config.migrationsDir)).filter((file) => file.endsWith(".sql")).sort();
  for (const filename of filenames) {
    if (applied.has(filename)) continue;
    const client = await pool.connect();
    try {
      await client.query("BEGIN");
      await client.query(await readFile(path.join(config.migrationsDir, filename), "utf8"));
      await client.query("INSERT INTO schema_migrations (id) VALUES ($1)", [filename]);
      await client.query("COMMIT");
      console.log(`Applied migration ${filename}`);
    } catch (error) {
      await client.query("ROLLBACK");
      throw error;
    } finally { client.release(); }
  }
}

export async function withTransaction<T>(work: (client: PoolClient) => Promise<T>): Promise<T> {
  const client = await pool.connect();
  try {
    await client.query("BEGIN");
    const result = await work(client);
    await client.query("COMMIT");
    return result;
  } catch (error) {
    await client.query("ROLLBACK");
    throw error;
  } finally {
    client.release();
  }
}
