require('dotenv').config();
const fs = require('fs');
const path = require('path');
const { Pool } = require('pg');

// db:setup ejecuta schema.sql (DROP TABLE ... CASCADE) + seed.sql sobre
// DATABASE_URL, que es la base de PRODUCCION. Un descuido aqui borra todos los
// datos reales. Exigimos una confirmacion explicita antes de tocar la BD.
const CONFIRM_TOKEN = 'si-borrar-produccion';

function hostOf(connectionString) {
  try {
    return new URL(connectionString).host;
  } catch {
    return '(host desconocido)';
  }
}

function assertConfirmed() {
  const url = process.env.DATABASE_URL;
  if (!url) {
    console.error('ABORTADO: DATABASE_URL no esta definida en .env');
    process.exit(1);
  }
  if (process.env.CONFIRM_WIPE !== CONFIRM_TOKEN) {
    console.error(
      `\nABORTADO: db:setup BORRA y resiembra la base en ${hostOf(url)}.\n` +
        'Corre schema.sql (DROP TABLE ... CASCADE) + seed.sql: se pierden TODOS\n' +
        'los datos reales y quedan solo los 3 usuarios demo del seed.\n\n' +
        'Si de verdad quieres borrar y resembrar esa base, vuelve a correr con:\n' +
        `  CONFIRM_WIPE=${CONFIRM_TOKEN} npm run db:setup\n`,
    );
    process.exit(1);
  }
}

async function main() {
  assertConfirmed();
  const pool = new Pool({
    connectionString: process.env.DATABASE_URL,
    ssl: { rejectUnauthorized: false },
  });
  const schema = fs.readFileSync(path.join(__dirname, '..', 'src', 'db', 'schema.sql'), 'utf8');
  const seed = fs.readFileSync(path.join(__dirname, '..', 'src', 'db', 'seed.sql'), 'utf8');
  try {
    console.log('Ejecutando schema.sql...');
    await pool.query(schema);
    console.log('Ejecutando seed.sql...');
    await pool.query(seed);
    console.log('Base de datos lista.');
  } finally {
    await pool.end();
  }
}

main().catch((err) => {
  console.error(err);
  process.exit(1);
});
