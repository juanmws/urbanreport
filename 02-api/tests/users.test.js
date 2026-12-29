const request = require('supertest');
const app = require('../src/app');
const pool = require('../src/db/pool');
const { resetDb, createCitizen, insertReport } = require('./helpers/testApp');

beforeEach(resetDb);
afterAll(async () => {
  await pool.end();
});

test('GET /api/users/me devuelve el perfil con conteo de reportes', async () => {
  const { token, user } = await createCitizen();
  await insertReport(user.id, { status: 'pendiente' });
  await insertReport(user.id, { status: 'resuelto' });
  const res = await request(app).get('/api/users/me').set('Authorization', `Bearer ${token}`);
  expect(res.status).toBe(200);
  expect(res.body.email).toBe(user.email);
  expect(res.body.reports.total).toBe(2);
  expect(res.body.reports.resuelto).toBe(1);
  expect(res.body.reports.pendiente).toBe(1);
});

test('GET /api/users/ranking ordena a los ciudadanos por puntos', async () => {
  const a = await createCitizen();
  const b = await createCitizen();
  await pool.query('UPDATE users SET points = 50 WHERE id = $1', [a.user.id]);
  await pool.query('UPDATE users SET points = 20 WHERE id = $1', [b.user.id]);
  const res = await request(app).get('/api/users/ranking').set('Authorization', `Bearer ${a.token}`);
  expect(res.status).toBe(200);
  expect(res.body[0].id).toBe(a.user.id);
  expect(res.body[0].points).toBeGreaterThanOrEqual(res.body[1].points);
});

test('GET /api/users/me requiere autenticacion', async () => {
  const res = await request(app).get('/api/users/me');
  expect(res.status).toBe(401);
});

test('GET /api/users/me responde 401 si el usuario del token ya no existe', async () => {
  const { token, user } = await createCitizen();
  await pool.query('DELETE FROM users WHERE id = $1', [user.id]);
  const res = await request(app).get('/api/users/me').set('Authorization', `Bearer ${token}`);
  expect(res.status).toBe(401);
});
