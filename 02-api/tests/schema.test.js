const pool = require('../src/db/pool');

afterAll(async () => {
  await pool.end();
});

test('el esquema crea las tablas esperadas', async () => {
  const res = await pool.query(
    `SELECT table_name FROM information_schema.tables
     WHERE table_schema = 'public'`
  );
  const names = res.rows.map((r) => r.table_name);
  expect(names).toEqual(
    expect.arrayContaining(['users', 'reports', 'report_status_history'])
  );
});
