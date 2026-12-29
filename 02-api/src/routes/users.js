const router = require('express').Router();
const authenticate = require('../middleware/auth');
const c = require('../controllers/usersController');

router.get('/me', authenticate, c.me);
router.get('/ranking', authenticate, c.ranking);

module.exports = router;
