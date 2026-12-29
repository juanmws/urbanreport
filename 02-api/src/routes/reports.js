const router = require('express').Router();
const authenticate = require('../middleware/auth');
const requireAdmin = require('../middleware/requireAdmin');
const upload = require('../middleware/upload');
const c = require('../controllers/reportsController');

router.get('/', authenticate, c.list);
router.post('/', authenticate, upload.single('photo'), c.create);
router.get('/:id', authenticate, c.detail);
router.put('/:id', authenticate, upload.single('photo'), c.update);
router.delete('/:id', authenticate, c.remove);
router.patch('/:id/status', authenticate, requireAdmin, c.changeStatus);

module.exports = router;
