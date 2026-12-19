const fs = require('fs');
const path = require('path');
const os = require('os');

const CONFIG_DIR = path.join(os.homedir(), '.appstoreconnect');
const CONFIG_FILE = path.join(CONFIG_DIR, 'config.json');

function ensureConfigDir() {
  if (!fs.existsSync(CONFIG_DIR)) {
    fs.mkdirSync(CONFIG_DIR, { recursive: true, mode: 0o700 });
  }
}

function loadConfig() {
  ensureConfigDir();
  let config = {
    issuerId: process.env.APP_STORE_CONNECT_ISSUER_ID || '',
    keyId: process.env.APP_STORE_CONNECT_KEY_ID || '',
    privateKey: process.env.APP_STORE_CONNECT_PRIVATE_KEY || '',
    privateKeyPath: process.env.APP_STORE_CONNECT_PRIVATE_KEY_PATH || '',
    port: parseInt(process.env.APP_STORE_CONNECT_MCP_PORT || '18200', 10),
  };

  if (fs.existsSync(CONFIG_FILE)) {
    try {
      const fileData = JSON.parse(fs.readFileSync(CONFIG_FILE, 'utf8'));
      config = { ...config, ...fileData };
    } catch (e) {
      console.error('Failed to parse config file:', e.message);
    }
  }

  // If privateKey is not provided directly, try to read from privateKeyPath
  if (!config.privateKey && config.privateKeyPath && fs.existsSync(config.privateKeyPath)) {
    try {
      config.privateKey = fs.readFileSync(config.privateKeyPath, 'utf8');
    } catch (e) {
      console.error('Failed to read private key from path:', e.message);
    }
  }

  // Also check standard key file in ~/.appstoreconnect/AuthKey_<keyId>.p8
  if (!config.privateKey && config.keyId) {
    const standardKeyPath = path.join(CONFIG_DIR, `AuthKey_${config.keyId}.p8`);
    if (fs.existsSync(standardKeyPath)) {
      try {
        config.privateKey = fs.readFileSync(standardKeyPath, 'utf8');
        config.privateKeyPath = standardKeyPath;
      } catch (_) {}
    }
  }

  return config;
}

function saveConfig(newConfig) {
  ensureConfigDir();
  const current = loadConfig();
  const merged = { ...current, ...newConfig };

  // If privateKey was passed and no specific path, save it in standard path
  if (merged.privateKey && merged.keyId) {
    const keyPath = path.join(CONFIG_DIR, `AuthKey_${merged.keyId}.p8`);
    try {
      fs.writeFileSync(keyPath, merged.privateKey.trim(), { mode: 0o600 });
      merged.privateKeyPath = keyPath;
    } catch (err) {
      console.error('Failed to save private key file:', err.message);
    }
  }

  fs.writeFileSync(CONFIG_FILE, JSON.stringify(merged, null, 2), { mode: 0o600 });
  return merged;
}

function isConfigured(config = loadConfig()) {
  return Boolean(config.issuerId && config.keyId && config.privateKey);
}

module.exports = {
  CONFIG_DIR,
  CONFIG_FILE,
  loadConfig,
  saveConfig,
  isConfigured,
};
