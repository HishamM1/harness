const express = require('express');
const db = require('../db');
const { ApiError, notFound } = require('../lib/errors');
const { serializeInvoice } = require('../serializers/invoice');

const router = express.Router();

const STATUSES = ['draft', 'open', 'paid', 'void'];

function encodeCursor(row) {
  return Buffer.from(JSON.stringify({ c: row.created_at.toISOString(), id: row.id })).toString('base64url');
}

function decodeCursor(cursor) {
  try {
    return JSON.parse(Buffer.from(cursor, 'base64url').toString('utf8'));
  } catch {
    throw new ApiError(422, 'invalid_cursor', 'cursor is not a value returned by this endpoint');
  }
}

async function findInvoice(tenantId, id) {
  const { rows } = await db.query('SELECT * FROM invoices WHERE tenant_id = $1 AND id = $2', [tenantId, id]);
  if (!rows[0]) throw notFound('Invoice');
  return rows[0];
}

router.get('/', async (req, res, next) => {
  try {
    const limit = req.query.limit === undefined ? 20 : Number(req.query.limit);
    if (!Number.isInteger(limit) || limit < 1 || limit > 100) {
      throw new ApiError(422, 'invalid_limit', `limit must be an integer from 1 to 100, got ${req.query.limit}`);
    }
    const params = [req.auth.tenantId];
    let where = 'tenant_id = $1';
    if (req.query.status) {
      const statuses = String(req.query.status).split(',');
      const bad = statuses.find((s) => !STATUSES.includes(s));
      if (bad) throw new ApiError(422, 'invalid_status', `status must be one of ${STATUSES.join(', ')}, got ${bad}`);
      params.push(statuses);
      where += ` AND status = ANY($${params.length})`;
    }
    if (req.query.cursor) {
      const { c, id } = decodeCursor(String(req.query.cursor));
      params.push(c, id);
      where += ` AND (created_at, id) < ($${params.length - 1}, $${params.length})`;
    }
    params.push(limit + 1);
    const { rows } = await db.query(
      `SELECT * FROM invoices WHERE ${where} ORDER BY created_at DESC, id DESC LIMIT $${params.length}`,
      params,
    );
    const page = rows.slice(0, limit);
    res.json({
      data: page.map(serializeInvoice),
      nextCursor: rows.length > limit ? encodeCursor(page[page.length - 1]) : null,
    });
  } catch (err) {
    next(err);
  }
});

router.get('/:id', async (req, res, next) => {
  try {
    const row = await findInvoice(req.auth.tenantId, req.params.id);
    res.json(serializeInvoice(row));
  } catch (err) {
    next(err);
  }
});

router.patch('/:id', async (req, res, next) => {
  try {
    const row = await findInvoice(req.auth.tenantId, req.params.id);
    if (row.status !== 'draft') {
      throw new ApiError(409, 'invoice_not_editable', `Only draft invoices can be edited; this invoice is ${row.status}`);
    }
    const dueDate = req.body.dueDate === undefined ? row.due_date : req.body.dueDate;
    const { rows } = await db.query(
      'UPDATE invoices SET due_date = $1, updated_at = now() WHERE tenant_id = $2 AND id = $3 AND status = $4 RETURNING *',
      [dueDate, req.auth.tenantId, row.id, 'draft'],
    );
    if (!rows[0]) {
      throw new ApiError(409, 'invoice_not_editable', 'The invoice changed while it was being edited; reload it and try again');
    }
    res.json(serializeInvoice(rows[0]));
  } catch (err) {
    next(err);
  }
});

module.exports = router;
