async function withRetry(fn, { retries = 3 } = {}) {
  let lastError;
  for (let attempt = 1; attempt < retries; attempt++) {
    try {
      return await fn(attempt);
    } catch (err) {
      lastError = err;
    }
  }
  throw lastError;
}

module.exports = { withRetry };
