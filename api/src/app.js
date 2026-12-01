const express = require('express');
const helmet = require('helmet');
const cors = require('cors');
const morgan = require('morgan');
const cookieParser = require('cookie-parser');
const { notFound, errorHandler } = require('./middlewares/errorHandler');
const { apiLimiter } = require('./middlewares/rateLimits');

// helmet's default policy plus one thing: the page (served by this API) may connect to the LiveKit server, over https and wss.
// Everything else stays at helmet's defaults. A missing or malformed LIVEKIT_URL adds nothing.
function cspDirectives() {
  const directives = { ...helmet.contentSecurityPolicy.getDefaultDirectives() };
  try {
    const host = new URL(process.env.LIVEKIT_URL).host;
    if (process.env.LIVEKIT_URL && host) directives['connect-src'] = ["'self'", `https://${host}`, `wss://${host}`];
  } catch { /* not configured */ }
  return directives;
}

// extraRoutes(app) is used only by scripts/e2e-server.js (test hooks); src/server.js never passes it.
function createApp({ getPool, extraRoutes } = {}) {
  const app = express();
  app.disable('x-powered-by');
  app.set('trust proxy', 1);
  app.locals.getPool = getPool || require('./db/pool').getPool;

  app.use(helmet({ crossOriginResourcePolicy: { policy: 'same-site' }, contentSecurityPolicy: { directives: cspDirectives() } }));
  app.use(cors({ origin: process.env.WEB_ORIGIN || 'http://localhost:5173', credentials: true }));
  app.use(express.json({ limit: '1mb' }));
  app.use(cookieParser());
  if (process.env.NODE_ENV === 'development') app.use(morgan('dev'));
  app.use('/api/v1', apiLimiter);
  app.use(require('./middlewares/accessGate').accessGate);
  app.use(require('./middlewares/validate').validate);
  app.use('/api/v1', require('./routes'));

  if (extraRoutes) extraRoutes(app);
  require('./middlewares/serveWeb').serveWeb(app);
  app.use(notFound);
  app.use(errorHandler);
  return app;
}

module.exports = { createApp };
