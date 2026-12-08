async function chargeCard({ customerId, paymentMethodId, amount, currency, reference }) {
  throw new Error('chargeCard calls the card processor in production');
}

module.exports = { chargeCard };
