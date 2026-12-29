const request = require('supertest');
const app = require('../src/app');
const pool = require('../src/db/pool');
const { resetDb, createCitizen, insertReport } = require('./helpers/testApp');

beforeEach(resetDb);
afterAll(async () => {
  await pool.end();
});

test('devuelve el reporte con author_name e historial', async () => {
  const { token, user } = await createCitizen();
  const r = await insertReport(user.id, { title: 'Detalle' });
  const res = await request(app).get(`/api/reports/${r.id}`).set('Authorization', `Bearer ${token}`);
  expect(res.status).toBe(200);
  expect(res.body.title).toBe('Detalle');
  expect(res.body.author_name).toBeDefined();
  expect(Array.isArray(res.body.history)).toBe(true);
});

test('404 cuando el reporte no existe', async () => {
  const { token } = await createCitizen();
  const res = await request(app).get('/api/reports/999999').set('Authorization', `Bearer ${token}`);
  expect(res.status).toBe(404);
});

test('400 cuando el id no es numerico', async () => {
  const { token } = await createCitizen();
  const res = await request(app).get('/api/reports/abc').set('Authorization', `Bearer ${token}`);
  expect(res.status).toBe(400);
});
