const jwt = require('jsonwebtoken');
const { loadConfig, isConfigured } = require('./config');

let cachedToken = null;
let tokenExpiresAt = 0;

function generateToken(customConfig = null) {
  const config = customConfig || loadConfig();

  if (!config.issuerId || !config.keyId || !config.privateKey) {
    throw new Error(
      'App Store Connect API 未配置或信息不完整。请确保提供了 Issuer ID、Key ID 和 .p8 私钥内容。'
    );
  }

  const now = Math.floor(Date.now() / 1000);

  // If cached and valid for at least 2 more minutes, reuse
  if (!customConfig && cachedToken && tokenExpiresAt - now > 120) {
    return cachedToken;
  }

  // Format private key if needed
  let privateKey = config.privateKey.trim();
  if (!privateKey.includes('-----BEGIN PRIVATE KEY-----')) {
    privateKey = `-----BEGIN PRIVATE KEY-----\n${privateKey}\n-----END PRIVATE KEY-----`;
  }

  const payload = {
    iss: config.issuerId,
    exp: now + 19 * 60, // 19 minutes expiration (Apple max is 20m)
    aud: 'appstoreconnect-v1',
  };

  const header = {
    alg: 'ES256',
    kid: config.keyId,
    typ: 'JWT',
  };

  const token = jwt.sign(payload, privateKey, {
    algorithm: 'ES256',
    header,
  });

  if (!customConfig) {
    cachedToken = token;
    tokenExpiresAt = payload.exp;
  }

  return token;
}

function clearCachedToken() {
  cachedToken = null;
  tokenExpiresAt = 0;
}

module.exports = {
  generateToken,
  clearCachedToken,
};
