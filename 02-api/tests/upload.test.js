const jwt = require('jsonwebtoken');
const request = require('supertest');
const app = require('../src/app');
const config = require('../src/config');
const errorHandler = require('../src/middleware/errorHandler');

const token = jwt.sign({ id: 1, role: 'citizen' }, config.JWT_SECRET);

test.each(['image/svg+xml', 'text/html', 'constructor'])('rechaza una foto de tipo %s', async (contentType) => {
  const res = await request(app)
    .post('/api/reports')
    .set('Authorization', `Bearer ${token}`)
    .attach('photo', Buffer.from('<svg/>'), { filename: 'x.svg', contentType });
  expect(res.status).toBe(400);
});

test('un error interno no revela su detalle', () => {
  const log = jest.spyOn(console, 'error').mockImplementation(() => {});
  const res = { status: jest.fn().mockReturnThis(), json: jest.fn() };
  errorHandler(new Error('detalle interno'), {}, res, () => {});
  log.mockRestore();
  expect(res.status).toHaveBeenCalledWith(500);
  expect(res.json).toHaveBeenCalledWith({ error: 'Error interno del servidor' });
});
