require('dotenv').config();
const fs = require('fs');
const path = require('path');
const { Pool } = require('pg');

// Ref del proyecto Supabase: en el session pooler va en el username (postgres.<ref>).
function projectRef(connectionString) {
  try {
    return new URL(connectionString).username;
  } catch {
    return null;
  }
}

module.exports = async () => {
  const dev = projectRef(process.env.DATABASE_URL);
  const test = projectRef(process.env.DATABASE_URL_TEST);
  if (!test) {
    throw new Error('DATABASE_URL_TEST no esta definida o es invalida en .env');
  }
  if (dev && dev === test) {
    if (process.env.ALLOW_SAME_PROJECT_DB === '1') {
      console.warn(
        '\n[AVISO] Tests corriendo contra el MISMO proyecto Supabase que dev. ' +
          'Al terminar, restaura los datos de demo con: node scripts/db-setup.js\n',
      );
    } else {
      throw new Error(
        'DATABASE_URL_TEST apunta al MISMO proyecto Supabase que DATABASE_URL. ' +
          'Los tests truncan las tablas y borrarian los datos de demo. ' +
          'Crea un segundo proyecto en Supabase solo para tests y pon su ' +
          'connection string (session pooler) en DATABASE_URL_TEST. ' +
          'Si ya paso, restaura con: node scripts/db-setup.js. ' +
          'Para forzar (sabiendo que borra la demo): ALLOW_SAME_PROJECT_DB=1 npm test',
      );
    }
  }

  const pool = new Pool({
    connectionString: process.env.DATABASE_URL_TEST,
    ssl: { rejectUnauthorized: false },
  });
  const schema = fs.readFileSync(path.join(__dirname, '..', '..', 'src', 'db', 'schema.sql'), 'utf8');
  try {
    await pool.query(schema);
  } finally {
    await pool.end();
  }
};
