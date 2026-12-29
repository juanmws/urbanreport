const pool = require('../db/pool');
const AppError = require('../utils/AppError');
const { isValidReportType, nextStatus } = require('../utils/validators');

async function list(req, res, next) {
  try {
    const { type, status, mine } = req.query;
    const conditions = [];
    const params = [];
    if (type) {
      params.push(type);
      conditions.push(`r.type = $${params.length}`);
    }
    if (status) {
      params.push(status);
      conditions.push(`r.status = $${params.length}`);
    }
    if (mine === 'true') {
      params.push(req.user.id);
      conditions.push(`r.user_id = $${params.length}`);
    }
    const where = conditions.length ? `WHERE ${conditions.join(' AND ')}` : '';
    const result = await pool.query(
      `SELECT r.*, u.name AS author_name
       FROM reports r
       JOIN users u ON u.id = r.user_id
       ${where}
       ORDER BY r.created_at DESC`,
      params
    );
    res.json(result.rows);
  } catch (err) {
    next(err);
  }
}

async function create(req, res, next) {
  try {
    const { type, title, description, latitude, longitude, address_ref } = req.body;
    if (!type || !isValidReportType(type)) throw new AppError(400, 'Tipo de reporte invalido');
    if (!title || !title.trim()) throw new AppError(400, 'El titulo es obligatorio');
    if (!description || !description.trim()) throw new AppError(400, 'La descripcion es obligatoria');
    if (!req.file) throw new AppError(400, 'La foto es obligatoria');
    const lat = Number(latitude);
    const lng = Number(longitude);
    if (Number.isNaN(lat) || Number.isNaN(lng)) throw new AppError(400, 'Coordenadas invalidas');

    const photoUrl = `/uploads/${req.file.filename}`;
    const client = await pool.connect();
    try {
      await client.query('BEGIN');
      const insert = await client.query(
        `INSERT INTO reports (user_id, type, title, description, photo_url, latitude, longitude, address_ref)
         VALUES ($1, $2, $3, $4, $5, $6, $7, $8) RETURNING *`,
        [req.user.id, type, title.trim(), description.trim(), photoUrl, lat, lng, address_ref || null]
      );
      await client.query('UPDATE users SET points = points + 10 WHERE id = $1', [req.user.id]);
      await client.query('COMMIT');
      res.status(201).json(insert.rows[0]);
    } catch (e) {
      await client.query('ROLLBACK');
      throw e;
    } finally {
      client.release();
    }
  } catch (err) {
    next(err);
  }
}

async function detail(req, res, next) {
  try {
    const id = Number(req.params.id);
    if (!Number.isInteger(id)) throw new AppError(400, 'ID invalido');
    const rep = await pool.query(
      `SELECT r.*, u.name AS author_name
       FROM reports r JOIN users u ON u.id = r.user_id
       WHERE r.id = $1`,
      [id]
    );
    if (rep.rows.length === 0) throw new AppError(404, 'Reporte no encontrado');
    const history = await pool.query(
      `SELECT h.*, u.name AS changed_by_name
       FROM report_status_history h
       LEFT JOIN users u ON u.id = h.changed_by
       WHERE h.report_id = $1
       ORDER BY h.changed_at ASC`,
      [id]
    );
    res.json({ ...rep.rows[0], history: history.rows });
  } catch (err) {
    next(err);
  }
}

async function update(req, res, next) {
  try {
    const id = Number(req.params.id);
    if (!Number.isInteger(id)) throw new AppError(400, 'ID invalido');
    const found = await pool.query('SELECT * FROM reports WHERE id = $1', [id]);
    if (found.rows.length === 0) throw new AppError(404, 'Reporte no encontrado');
    const report = found.rows[0];
    const canEdit = req.user.role === 'admin' || report.user_id === req.user.id;
    if (!canEdit) throw new AppError(403, 'No puedes editar este reporte');

    const type = req.body.type ?? report.type;
    if (!isValidReportType(type)) throw new AppError(400, 'Tipo de reporte invalido');
    const title = (req.body.title ?? report.title).trim();
    const description = (req.body.description ?? report.description).trim();
    const addressRef = req.body.address_ref ?? report.address_ref;
    if (!title) throw new AppError(400, 'El titulo es obligatorio');
    if (!description) throw new AppError(400, 'La descripcion es obligatoria');
    const photoUrl = req.file ? `/uploads/${req.file.filename}` : report.photo_url;

    const updated = await pool.query(
      `UPDATE reports
       SET type = $1, title = $2, description = $3, address_ref = $4, photo_url = $5, updated_at = now()
       WHERE id = $6 RETURNING *`,
      [type, title, description, addressRef, photoUrl, id]
    );
    res.json(updated.rows[0]);
  } catch (err) {
    next(err);
  }
}

async function remove(req, res, next) {
  try {
    const id = Number(req.params.id);
    if (!Number.isInteger(id)) throw new AppError(400, 'ID invalido');
    const found = await pool.query('SELECT * FROM reports WHERE id = $1', [id]);
    if (found.rows.length === 0) throw new AppError(404, 'Reporte no encontrado');
    const report = found.rows[0];
    const canDelete = req.user.role === 'admin' || report.user_id === req.user.id;
    if (!canDelete) throw new AppError(403, 'No puedes eliminar este reporte');

    const client = await pool.connect();
    try {
      await client.query('BEGIN');
      await client.query('DELETE FROM reports WHERE id = $1', [id]);
      await client.query('UPDATE users SET points = GREATEST(points - 10, 0) WHERE id = $1', [report.user_id]);
      await client.query('COMMIT');
      res.status(204).send();
    } catch (e) {
      await client.query('ROLLBACK');
      throw e;
    } finally {
      client.release();
    }
  } catch (err) {
    next(err);
  }
}

async function changeStatus(req, res, next) {
  try {
    const id = Number(req.params.id);
    if (!Number.isInteger(id)) throw new AppError(400, 'ID invalido');
    const { status } = req.body;
    const found = await pool.query('SELECT * FROM reports WHERE id = $1', [id]);
    if (found.rows.length === 0) throw new AppError(404, 'Reporte no encontrado');
    const report = found.rows[0];
    const expected = nextStatus(report.status);
    if (!expected) throw new AppError(400, 'El reporte ya esta resuelto');
    if (status !== expected) throw new AppError(400, `El estado solo puede avanzar a "${expected}"`);

    const client = await pool.connect();
    try {
      await client.query('BEGIN');
      const upd = await client.query(
        'UPDATE reports SET status = $1, updated_at = now() WHERE id = $2 RETURNING *',
        [status, id]
      );
      await client.query(
        `INSERT INTO report_status_history (report_id, old_status, new_status, changed_by)
         VALUES ($1, $2, $3, $4)`,
        [id, report.status, status, req.user.id]
      );
      if (status === 'resuelto') {
        await client.query('UPDATE users SET points = points + 25 WHERE id = $1', [report.user_id]);
      }
      await client.query('COMMIT');
      res.json(upd.rows[0]);
    } catch (e) {
      await client.query('ROLLBACK');
      throw e;
    } finally {
      client.release();
    }
  } catch (err) {
    next(err);
  }
}

module.exports = { list, create, detail, update, remove, changeStatus };
