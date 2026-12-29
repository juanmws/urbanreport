const request = require('supertest');
const app = require('../src/app');
const pool = require('../src/db/pool');
const { resetDb, createCitizen, createAdmin, insertReport } = require('./helpers/testApp');

beforeEach(resetDb);
afterAll(async () => {
  await pool.end();
});

test('el dueno elimina su reporte pendiente y pierde 10 puntos', async () => {
  const { token, user } = await createCitizen();
  await pool.query('UPDATE users SET points = 10 WHERE id = $1', [user.id]);
  const r = await insertReport(user.id, { status: 'pendiente' });
  const res = await request(app).delete(`/api/reports/${r.id}`).set('Authorization', `Bearer ${token}`);
  expect(res.status).toBe(204);
  const check = await pool.query('SELECT * FROM reports WHERE id = $1', [r.id]);
  expect(check.rows).toHaveLength(0);
  const pts = await pool.query('SELECT points FROM users WHERE id = $1', [user.id]);
  expect(pts.rows[0].points).toBe(0);
});

test('el dueno elimina su reporte aunque no este pendiente', async () => {
  const { token, user } = await createCitizen();
  const r = await insertReport(user.id, { status: 'resuelto' });
  const res = await request(app).delete(`/api/reports/${r.id}`).set('Authorization', `Bearer ${token}`);
  expect(res.status).toBe(204);
  const check = await pool.query('SELECT * FROM reports WHERE id = $1', [r.id]);
  expect(check.rows).toHaveLength(0);
});

test('no elimina un reporte ajeno (403)', async () => {
  const a = await createCitizen();
  const b = await createCitizen();
  const r = await insertReport(a.user.id, { status: 'pendiente' });
  const res = await request(app).delete(`/api/reports/${r.id}`).set('Authorization', `Bearer ${b.token}`);
  expect(res.status).toBe(403);
});

test('el admin elimina un reporte ajeno pendiente y el dueno pierde 10 puntos', async () => {
  const admin = await createAdmin();
  const { user } = await createCitizen();
  await pool.query('UPDATE users SET points = 10 WHERE id = $1', [user.id]);
  const r = await insertReport(user.id, { status: 'pendiente' });
  const res = await request(app).delete(`/api/reports/${r.id}`).set('Authorization', `Bearer ${admin.token}`);
  expect(res.status).toBe(204);
  const check = await pool.query('SELECT * FROM reports WHERE id = $1', [r.id]);
  expect(check.rows).toHaveLength(0);
  const pts = await pool.query('SELECT points FROM users WHERE id = $1', [user.id]);
  expect(pts.rows[0].points).toBe(0);
});

test('el admin elimina un reporte aunque no este pendiente', async () => {
  const admin = await createAdmin();
  const { user } = await createCitizen();
  const r = await insertReport(user.id, { status: 'en_proceso' });
  const res = await request(app).delete(`/api/reports/${r.id}`).set('Authorization', `Bearer ${admin.token}`);
  expect(res.status).toBe(204);
  const check = await pool.query('SELECT * FROM reports WHERE id = $1', [r.id]);
  expect(check.rows).toHaveLength(0);
});
