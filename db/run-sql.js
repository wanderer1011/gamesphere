// Usage: npm run db:restore   (or: node db/run-sql.js db/schema.sql)
// Runs a .sql file against DATABASE_URL from .env / js/.env.
import fs from 'fs';
import pg from 'pg';
import dotenv from 'dotenv';
import { dirname, join } from 'path';
import { fileURLToPath } from 'url';

const root = join(dirname(fileURLToPath(import.meta.url)), '..');
dotenv.config({ path: join(root, '.env.local') });
dotenv.config({ path: join(root, '.env') });
dotenv.config({ path: join(root, 'js', '.env') });

const file = process.argv[2];
if (!file || !process.env.DATABASE_URL) {
  console.error('Need a .sql file argument and DATABASE_URL set in .env');
  process.exit(1);
}
const client = new pg.Client({
  connectionString: process.env.DATABASE_URL,
  ssl: process.env.DATABASE_SSL === 'false' ? false : { rejectUnauthorized: false },
});
await client.connect();
try {
  await client.query(fs.readFileSync(file, 'utf8'));
  for (const t of ['users', 'posts', 'replies']) {
    const { rows } = await client.query(`SELECT count(*) FROM ${t}`);
    console.log(`${t}: ${rows[0].count} rows`);
  }
  console.log('Done.');
} catch (e) {
  console.error('Failed:', e.message);
  process.exitCode = 1;
} finally {
  await client.end();
}
