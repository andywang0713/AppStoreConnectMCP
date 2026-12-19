#!/usr/bin/env node

const http = require('http');
const url = require('url');
const { McpServer } = require('@modelcontextprotocol/sdk/server/mcp.js');
const { StdioServerTransport } = require('@modelcontextprotocol/sdk/server/stdio.js');
const { SSEServerTransport } = require('@modelcontextprotocol/sdk/server/sse.js');

const { loadConfig, saveConfig, isConfigured } = require('./config');
const { clearCachedToken } = require('./jwt');
const { AppStoreConnectClient } = require('./api-client');
const { registerTools } = require('./tools');
const { getDashboardHtml } = require('./dashboard');

function createMcpServer() {
  const server = new McpServer({
    name: 'appstore-connect-mcp',
    version: '1.0.0',
  });
  registerTools(server);
  return server;
}

async function runStdio() {
  const server = createMcpServer();
  const transport = new StdioServerTransport();
  await server.connect(transport);
  // Stdio logging must go to stderr
  console.error('[App Store Connect MCP] Stdio 模式已启动');
}

async function runSSE(port) {
  const config = loadConfig();
  const listenPort = port || config.port || 18200;

  // Map to store active SSE sessions
  const sessions = new Map();

  const httpServer = http.createServer(async (req, res) => {
    const parsedUrl = url.parse(req.url, true);
    const pathname = parsedUrl.pathname;

    // CORS headers
    res.setHeader('Access-Control-Allow-Origin', '*');
    res.setHeader('Access-Control-Allow-Methods', 'GET, POST, OPTIONS');
    res.setHeader('Access-Control-Allow-Headers', 'Content-Type, Authorization');

    if (req.method === 'OPTIONS') {
      res.writeHead(204);
      res.end();
      return;
    }

    // Web Dashboard for Browser / Windows / Cross-platform
    if (pathname === '/dashboard' || (pathname === '/' && req.headers.accept && req.headers.accept.includes('text/html'))) {
      const configured = isConfigured();
      const currentConfig = loadConfig();
      const html = getDashboardHtml(currentConfig, configured, listenPort);
      res.writeHead(200, { 'Content-Type': 'text/html; charset=utf-8' });
      res.end(html);
      return;
    }

    // Health Check / API Root
    if (pathname === '/health' || pathname === '/') {
      const configured = isConfigured();
      const currentConfig = loadConfig();
      res.writeHead(200, { 'Content-Type': 'application/json; charset=utf-8' });
      res.end(
        JSON.stringify({
          status: 'ok',
          service: 'App Store Connect MCP',
          version: '1.0.0',
          configured,
          port: listenPort,
          keyId: currentConfig.keyId || null,
          issuerId: currentConfig.issuerId || null,
        })
      );
      return;
    }

    // Read body helper
    const readJsonBody = () =>
      new Promise((resolve, reject) => {
        let body = '';
        req.on('data', (chunk) => (body += chunk));
        req.on('end', () => {
          try {
            resolve(body ? JSON.parse(body) : {});
          } catch (e) {
            reject(new Error('Invalid JSON payload'));
          }
        });
        req.on('error', reject);
      });

    // API: Get Config
    if (pathname === '/api/config' && req.method === 'GET') {
      const current = loadConfig();
      res.writeHead(200, { 'Content-Type': 'application/json; charset=utf-8' });
      res.end(
        JSON.stringify({
          configured: isConfigured(current),
          issuerId: current.issuerId || '',
          keyId: current.keyId || '',
          privateKeyPath: current.privateKeyPath || '',
          hasPrivateKey: Boolean(current.privateKey),
          port: current.port || 18200,
        })
      );
      return;
    }

    // API: Test Connection
    if (pathname === '/api/test-connection' && req.method === 'POST') {
      try {
        const body = await readJsonBody();
        const testConfig = {
          issuerId: body.issuerId || loadConfig().issuerId,
          keyId: body.keyId || loadConfig().keyId,
          privateKey: body.privateKey || loadConfig().privateKey,
          privateKeyPath: body.privateKeyPath || loadConfig().privateKeyPath,
        };
        const testClient = new AppStoreConnectClient(testConfig);
        const result = await testClient.testConnection();
        res.writeHead(200, { 'Content-Type': 'application/json; charset=utf-8' });
        res.end(JSON.stringify(result));
      } catch (err) {
        res.writeHead(400, { 'Content-Type': 'application/json; charset=utf-8' });
        res.end(JSON.stringify({ success: false, message: err.message }));
      }
      return;
    }

    // API: Save Config
    if (pathname === '/api/save-config' && req.method === 'POST') {
      try {
        const body = await readJsonBody();
        const saved = saveConfig(body);
        clearCachedToken();
        res.writeHead(200, { 'Content-Type': 'application/json; charset=utf-8' });
        res.end(
          JSON.stringify({
            success: true,
            message: '配置已保存成功！',
            configured: isConfigured(saved),
            issuerId: saved.issuerId,
            keyId: saved.keyId,
          })
        );
      } catch (err) {
        res.writeHead(400, { 'Content-Type': 'application/json; charset=utf-8' });
        res.end(JSON.stringify({ success: false, message: err.message }));
      }
      return;
    }

    // MCP: SSE Endpoint
    if (pathname === '/sse' && req.method === 'GET') {
      try {
        const server = createMcpServer();
        const transport = new SSEServerTransport('/message', res);
        sessions.set(transport.sessionId, transport);

        transport.onclose = () => {
          sessions.delete(transport.sessionId);
        };

        await server.connect(transport);
      } catch (err) {
        console.error('SSE connect error:', err);
        if (!res.headersSent) {
          res.writeHead(500, { 'Content-Type': 'text/plain' });
          res.end('SSE Connection Error');
        }
      }
      return;
    }

    // MCP: Message Endpoint for SSE
    if (pathname === '/message' && req.method === 'POST') {
      const sessionId = parsedUrl.query.sessionId;
      const transport = sessions.get(sessionId);
      if (!transport) {
        res.writeHead(404, { 'Content-Type': 'text/plain' });
        res.end(`Session not found: ${sessionId}`);
        return;
      }
      await transport.handlePostMessage(req, res);
      return;
    }

    // 404
    res.writeHead(404, { 'Content-Type': 'text/plain' });
    res.end('Not Found');
  });

  httpServer.listen(listenPort, '127.0.0.1', () => {
    console.log(`[App Store Connect MCP] SSE 服务运行中: http://127.0.0.1:${listenPort}/sse`);
    console.log(`[App Store Connect MCP] 健康检查: http://127.0.0.1:${listenPort}/health`);
  });

  // Graceful shutdown
  const shutdown = () => {
    console.log('\n[App Store Connect MCP] 服务正在停止...');
    httpServer.close(() => {
      process.exit(0);
    });
  };

  process.on('SIGINT', shutdown);
  process.on('SIGTERM', shutdown);
}

async function main() {
  const args = process.argv.slice(2);
  const isSSE = args.includes('--sse') || process.env.MCP_TRANSPORT === 'sse';
  let portArg = 18200;

  const portIdx = args.indexOf('--port');
  if (portIdx !== -1 && args[portIdx + 1]) {
    portArg = parseInt(args[portIdx + 1], 10);
  }

  if (isSSE) {
    await runSSE(portArg);
  } else {
    await runStdio();
  }
}

main().catch((err) => {
  console.error('[App Store Connect MCP Fatal Error]', err);
  process.exit(1);
});
