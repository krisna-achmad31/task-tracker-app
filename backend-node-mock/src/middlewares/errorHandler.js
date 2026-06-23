const { ApiError } = require('../utils/apiError');

// eslint-disable-next-line no-unused-vars
function errorHandler(err, req, res, next) {
  if (err instanceof ApiError) {
    return res.status(err.statusCode).json({
      error: { message: err.message, details: err.details || null },
    });
  }

  console.error('Unexpected error:', err);
  return res.status(500).json({
    error: { message: 'Internal server error' },
  });
}

function notFoundHandler(req, res) {
  res.status(404).json({ error: { message: `Route ${req.method} ${req.originalUrl} not found` } });
}

module.exports = { errorHandler, notFoundHandler };
