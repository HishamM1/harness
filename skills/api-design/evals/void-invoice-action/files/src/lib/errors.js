class ApiError extends Error {
  constructor(status, code, message) {
    super(message);
    this.status = status;
    this.code = code;
  }
}

const notFound = (what) => new ApiError(404, 'not_found', `${what} not found`);

function errorHandler(err, req, res, next) {
  const status = err instanceof ApiError ? err.status : 500;
  const code = err instanceof ApiError ? err.code : 'internal_error';
  const message = err instanceof ApiError ? err.message : 'Something went wrong on our side';
  if (status === 500) {
    console.error({ requestId: req.id, tenantId: req.auth && req.auth.tenantId, err });
  }
  res.status(status).json({ error: { code, message, requestId: req.id } });
}

module.exports = { ApiError, notFound, errorHandler };
