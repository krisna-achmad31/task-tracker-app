const store = require('../data/store');
const { ApiError } = require('../utils/apiError');
const { asyncHandler } = require('../utils/asyncHandler');

/**
 * GET /api/tasks
 * Supports simple pagination via ?page=1&limit=10 (defaults return everything
 * if not provided) so the Flutter client can implement infinite scroll.
 */
const getTasks = asyncHandler(async (req, res) => {
  const all = store.getAll();

  const { page, limit } = req.query;
  if (!page && !limit) {
    return res.json({ data: all, meta: { total: all.length } });
  }

  const pageNum = Math.max(parseInt(page, 10) || 1, 1);
  const limitNum = Math.max(parseInt(limit, 10) || 10, 1);
  const start = (pageNum - 1) * limitNum;
  const paginated = all.slice(start, start + limitNum);

  res.json({
    data: paginated,
    meta: {
      total: all.length,
      page: pageNum,
      limit: limitNum,
      hasMore: start + limitNum < all.length,
    },
  });
});

/** GET /api/tasks/:id */
const getTaskById = asyncHandler(async (req, res) => {
  const task = store.getById(req.params.id);
  if (!task) throw new ApiError(404, `Task with id "${req.params.id}" was not found`);
  res.json({ data: task });
});

/** POST /api/tasks */
const createTask = asyncHandler(async (req, res) => {
  const { title, description } = req.body || {};

  const errors = {};
  if (!title || typeof title !== 'string' || !title.trim()) {
    errors.title = 'title is required';
  }
  if (!description || typeof description !== 'string' || !description.trim()) {
    errors.description = 'description is required';
  }
  if (Object.keys(errors).length > 0) {
    throw new ApiError(400, 'Validation failed', errors);
  }

  const task = store.create({ title: title.trim(), description: description.trim() });
  res.status(201).json({ data: task });
});

/** PATCH /api/tasks/:id/status */
const updateTaskStatus = asyncHandler(async (req, res) => {
  const { status } = req.body || {};
  const allowed = ['pending', 'done'];

  if (!status || !allowed.includes(status)) {
    throw new ApiError(400, 'Validation failed', {
      status: `status must be one of: ${allowed.join(', ')}`,
    });
  }

  const task = store.updateStatus(req.params.id, status);
  if (!task) throw new ApiError(404, `Task with id "${req.params.id}" was not found`);

  res.json({ data: task });
});

/** DELETE /api/tasks/:id (extra, not required but harmless) */
const deleteTask = asyncHandler(async (req, res) => {
  const removed = store.remove(req.params.id);
  if (!removed) throw new ApiError(404, `Task with id "${req.params.id}" was not found`);
  res.status(204).send();
});

module.exports = { getTasks, getTaskById, createTask, updateTaskStatus, deleteTask };
