const crypto = require('node:crypto');

function requestId(req, res, next) {
  req.id = req.get('Request-Id') || `req_${crypto.randomUUID()}`;
  res.set('Request-Id', req.id);
  next();
}

module.exports = { requestId };
