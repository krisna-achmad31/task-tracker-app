const express = require('express');
const ctrl = require('../controllers/taskController');

const router = express.Router();

router.get('/', ctrl.getTasks);
router.post('/', ctrl.createTask);
router.get('/:id', ctrl.getTaskById);
router.patch('/:id/status', ctrl.updateTaskStatus);
router.delete('/:id', ctrl.deleteTask);

module.exports = router;
