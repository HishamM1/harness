function formatMoney(cents) {
  return `$${cents / 100}`;
}

module.exports = { formatMoney };
