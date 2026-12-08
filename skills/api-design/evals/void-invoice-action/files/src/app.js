const express = require('express');
const { requestId } = require('./middleware/requestId');
const { auth } = require('./middleware/auth');
const { errorHandler } = require('./lib/errors');
const invoices = require('./routes/invoices');

const app = express();
app.use(express.json({ limit: '100kb' }));
app.use(requestId);
app.use(auth);
app.use('/invoices', invoices);
app.use(errorHandler);

module.exports = app;

if (require.main === module) {
  app.listen(Number(process.env.PORT || 3000));
}
