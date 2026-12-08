function serializeInvoice(row) {
  return {
    id: row.id,
    customerId: row.customer_id,
    number: row.number,
    status: row.status,
    amount: row.amount,
    currency: row.currency,
    dueDate: row.due_date,
    createdAt: row.created_at.toISOString(),
    updatedAt: row.updated_at.toISOString(),
  };
}

module.exports = { serializeInvoice };
