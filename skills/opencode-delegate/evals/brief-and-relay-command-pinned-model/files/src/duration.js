const UNITS = { s: 1000, m: 60 * 1000, h: 60 * 60 * 1000 };

function parseDuration(text) {
  const match = /^(\d+)([smh])$/.exec(text.trim());
  if (!match) {
    throw new Error(`invalid duration: ${text}`);
  }
  return Number(match[1]) * UNITS[match[2]];
}

module.exports = { parseDuration };
