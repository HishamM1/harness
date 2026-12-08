const { ApiError } = require('../lib/errors');
const { verifyToken } = require('../lib/tokens');

async function auth(req, res, next) {
  const header = req.get('Authorization') || '';
  const token = header.startsWith('Bearer ') ? header.slice(7) : null;
  if (!token) return next(new ApiError(401, 'unauthenticated', 'Missing bearer token'));
  try {
    const claims = await verifyToken(token);
    req.auth = { userId: claims.sub, tenantId: claims.tenant };
    next();
  } catch {
    next(new ApiError(401, 'unauthenticated', 'Invalid or expired token'));
  }
}

module.exports = { auth };
