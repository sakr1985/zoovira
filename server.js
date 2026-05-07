require('dotenv').config();
const express   = require('express');
const cors      = require('cors');
const helmet    = require('helmet');
const morgan    = require('morgan');
const rateLimit = require('express-rate-limit');
const http      = require('http');

const app    = express();
const server = http.createServer(app);
const PORT   = process.env.PORT || 5000;

// Middleware
app.use(helmet({ contentSecurityPolicy: false }));
app.use(cors({ origin: process.env.FRONTEND_URL || 'http://localhost:3000', credentials: true }));
app.use(morgan('dev'));
app.use(express.json({ limit: '10mb' }));
app.use(express.urlencoded({ extended: true }));

// Rate limit
app.use('/api/', rateLimit({ windowMs: 15*60*1000, max: 200, message: { error: 'طلبات كثيرة' } }));

// Routes
app.use('/api/auth',          require('./routes/auth'));
app.use('/api/users',         require('./routes/users'));
app.use('/api/providers',     require('./routes/providers'));
app.use('/api/pets',          require('./routes/pets'));
app.use('/api/bookings',      require('./routes/bookings'));
app.use('/api/consultations', require('./routes/consultations'));
app.use('/api/payments',      require('./routes/payments'));
app.use('/api/articles',      require('./routes/articles'));
app.use('/api/notifications', require('./routes/notifications'));
app.use('/api/admin',         require('./routes/admin'));
app.use('/',                  require('./routes/seo'));

// Health check
app.get('/health', (req, res) => res.json({ status: 'OK', app: 'Zoovira API', version: '1.0.0' }));

// 404
app.use('*', (req, res) => res.status(404).json({ error: 'المسار غير موجود' }));

// Error handler
app.use((err, req, res, next) => {
  console.error(err.message);
  res.status(err.status || 500).json({ error: err.message || 'خطأ في الخادم' });
});

server.listen(PORT, () => console.log(`🐾 Zoovira API running on port ${PORT}`));
module.exports = app;
