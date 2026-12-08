const { applyCoupon } = require('./pricing');

function cartTotal(items, coupon) {
  const subtotal = items.reduce((sum, item) => sum + item.price, 0);
  return applyCoupon(subtotal, coupon);
}

module.exports = { cartTotal };
