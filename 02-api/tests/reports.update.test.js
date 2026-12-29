const request = require('supertest');
const app = require('../src/app');
const pool = require('../src/db/pool');
const { resetDb, createCitizen, createAdmin, insertReport } = require('./helpers/testApp');

beforeEach(resetDb);
afterAll(async () => {
  await pool.end();
});

test('el dueno edita su reporte pendiente', async () => {
  const { token, user } = await createCitizen();
  const r = await insertReport(user.id, { title: 'Viejo', status: 'pendiente' });
  const res = await request(app)
    .put(`/api/reports/${r.id}`)
    .set('Authorization', `Bearer ${token}`)
    .send({ title: 'Nuevo titulo' });
  expect(res.status).toBe(200);
  expect(res.body.title).toBe('Nuevo titulo');
});

test('no puede editar un reporte ajeno (403)', async () => {
  const a = await createCitizen();
  const b = await createCitizen();
  const r = await insertReport(a.user.id, {});
  const res = await request(app)
    .put(`/api/reports/${r.id}`)
    .set('Authorization', `Bearer ${b.token}`)
    .send({ title: 'hack' });
  expect(res.status).toBe(403);
});

test('el dueno edita su reporte aunque no este pendiente', async () => {
  const { token, user } = await createCitizen();
  const r = await insertReport(user.id, { status: 'en_proceso' });
  const res = await request(app)
    .put(`/api/reports/${r.id}`)
    .set('Authorization', `Bearer ${token}`)
    .send({ title: 'Corregido' });
  expect(res.status).toBe(200);
  expect(res.body.title).toBe('Corregido');
});

test('el admin edita un reporte ajeno en cualquier estado', async () => {
  const admin = await createAdmin();
  const { user } = await createCitizen();
  const r = await insertReport(user.id, { status: 'resuelto' });
  const res = await request(app)
    .put(`/api/reports/${r.id}`)
    .set('Authorization', `Bearer ${admin.token}`)
    .send({ title: 'Moderado' });
  expect(res.status).toBe(200);
  expect(res.body.title).toBe('Moderado');
});
