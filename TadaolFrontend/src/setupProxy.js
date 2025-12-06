const { createProxyMiddleware } = require('http-proxy-middleware');

module.exports = function(app) {
  app.use(
    '/api',
    createProxyMiddleware({
      target: 'http://localhost:7001',
      changeOrigin: true,
      pathRewrite: {
        '^/api': '/api',
      },
    })
  );

  app.use(
    '/tradingHub',
    createProxyMiddleware({
      target: 'ws://localhost:7001',
      ws: true,
      changeOrigin: true,
    })
  );
};
