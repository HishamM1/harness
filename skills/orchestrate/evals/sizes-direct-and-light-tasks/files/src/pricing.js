function applyCoupon(amount, coupon) {
  if (!coupon) {
    return amount;
  }
  return Math.round(amount * (1 - coupon.percent / 100) * 100) / 100;
}

module.exports = { applyCoupon };
