class Session {
  constructor(api) {
    this.api = api;
    this.token = null;
    this.expiresAt = 0;
  }

  async getToken() {
    if (Date.now() < this.expiresAt) {
      return this.token;
    }
    const { token, ttlMs } = await this.api.refresh();
    this.token = token;
    this.expiresAt = Date.now() + ttlMs;
    return token;
  }
}

module.exports = { Session };
