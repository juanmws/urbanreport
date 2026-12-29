const pool = require('../db/pool');
const AppError = require('../utils/AppError');

async function me(req, res, next) {
  try {
    const u = await pool.query(
      'SELECT id, name, email, role, points FROM users WHERE id = $1',
      [req.user.id]
    );
    // 401 (no 404): si el usuario ya no existe la app debe cerrar la sesion.
    if (u.rows.length === 0) throw new AppError(401, 'Sesion invalida, inicia sesion de nuevo');
    const counts = await pool.query(
      `SELECT status, COUNT(*)::int AS count FROM reports WHERE user_id = $1 GROUP BY status`,
      [req.user.id]
    );
    const reports = { pendiente: 0, en_proceso: 0, resuelto: 0, total: 0 };
    for (const row of counts.rows) {
      reports[row.status] = row.count;
      reports.total += row.count;
    }
    res.json({ ...u.rows[0], reports });
  } catch (err) {
    next(err);
  }
}

async function ranking(req, res, next) {
  try {
    const result = await pool.query(
      `SELECT id, name, points FROM users
       WHERE role = 'citizen'
       ORDER BY points DESC, name ASC
       LIMIT 10`
    );
    res.json(result.rows);
  } catch (err) {
    next(err);
  }
}

module.exports = { me, ranking };
