async function withRetry(fn, { retries = 3 } = {}) {
  for (let attempt = 1; attempt <= retries; attempt++) {
    try {
      return await fn(attempt);
    } catch (err) {
      if (attempt === retries) {
        return null;
      }
    }
  }
  return null;
}

module.exports = { withRetry };
