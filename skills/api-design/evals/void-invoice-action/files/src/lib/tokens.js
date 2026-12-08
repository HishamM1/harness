async function verifyToken(token) {
  throw new Error('verifyToken is wired to the identity provider in production');
}

module.exports = { verifyToken };
