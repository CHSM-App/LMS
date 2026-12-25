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
  // Dev only: a phone on the local network loads the page over plain http, and this directive would make it fetch
  // the scripts over https (which the dev server does not speak), leaving a white page. Production keeps it.
  // (null, not delete: helmet adds a missing default back.)
  if (process.env.NODE_ENV === 'development') directives['upgrade-insecure-requests'] = null;
  // Video players the teacher can pick (see VideoFrame.jsx). Without this the default-src rule blocks every video iframe.
  directives['frame-src'] = ["'self'", 'https://www.youtube-nocookie.com', 'https://player.vimeo.com', 'https://iframe.mediadelivery.net'];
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
  const webOrigin = process.env.WEB_ORIGIN || 'http://localhost:5173';
  // Dev only: `flutter run -d chrome` serves on a random localhost port.
  const devLocal = /^http:\/\/(localhost|127\.0\.0\.1|192\.168\.\d+\.\d+):\d+$/;
  app.use(cors({ origin: (o, cb) => cb(null, o === webOrigin || (process.env.NODE_ENV === 'development' && devLocal.test(o || '')) ? o || true : false), credentials: true }));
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
