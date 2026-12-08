const { toCsv } = require('./csv');

function exportOrders(orders) {
  return JSON.stringify(orders);
}

module.exports = { exportOrders };
