const fs = require('fs');
const path = require('path');
const { generateToken } = require('./jwt');

const BASE_URL = 'https://api.appstoreconnect.apple.com';

class AppStoreConnectClient {
  constructor(config = null) {
    this.config = config;
  }

  async request(endpoint, options = {}) {
    const token = generateToken(this.config);
    const url = endpoint.startsWith('http') ? endpoint : `${BASE_URL}${endpoint}`;

    const headers = {
      Authorization: `Bearer ${token}`,
      Accept: 'application/json',
      ...options.headers,
    };

    if (options.body && typeof options.body === 'object' && !(options.body instanceof Buffer)) {
      headers['Content-Type'] = 'application/json';
      options.body = JSON.stringify(options.body);
    }

    const response = await fetch(url, {
      ...options,
      headers,
    });

    if (response.status === 204) {
      return { success: true };
    }

    const contentType = response.headers.get('content-type') || '';
    let responseData = null;
    if (contentType.includes('application/json') || contentType.includes('application/vnd.api+json')) {
      responseData = await response.json();
    } else {
      const text = await response.text();
      try {
        responseData = JSON.parse(text);
      } catch (_) {
        responseData = { text };
      }
    }

    if (!response.ok) {
      let errorMsg = `HTTP ${response.status} ${response.statusText}`;
      if (responseData && responseData.errors && Array.isArray(responseData.errors)) {
        errorMsg = responseData.errors
          .map((e) => `[${e.code || e.status}] ${e.title || ''}: ${e.detail || ''}`)
          .join('; ');
      }
      const error = new Error(errorMsg);
      error.status = response.status;
      error.errors = responseData?.errors;
      throw error;
    }

    return responseData;
  }

  // --- Test Connection ---
  async testConnection() {
    try {
      const res = await this.request('/v1/apps?limit=1');
      const count = res.meta?.paging?.total || (res.data ? res.data.length : 0);
      return {
        success: true,
        message: '连接成功！App Store Connect API 凭证有效。',
        appsSampleCount: count,
      };
    } catch (err) {
      return {
        success: false,
        message: `连接失败: ${err.message}`,
        status: err.status,
      };
    }
  }

  // --- Apps ---
  async listApps(limit = 50) {
    const res = await this.request(`/v1/apps?limit=${limit}&fields[apps]=name,bundleId,sku,primaryLocale`);
    return res.data || [];
  }

  async getApp(appId) {
    const res = await this.request(
      `/v1/apps/${appId}?include=appStoreVersions,appInfos&fields[appStoreVersions]=versionString,appStoreState,platform`
    );
    return res;
  }

  // --- Versions ---
  async listAppVersions(appId, platform = 'IOS') {
    let url = `/v1/apps/${appId}/appStoreVersions?filter[platform]=${platform}&limit=20`;
    const res = await this.request(url);
    return res.data || [];
  }

  async getAppVersion(versionId) {
    const res = await this.request(`/v1/appStoreVersions/${versionId}`);
    return res.data;
  }

  async createAppVersion(appId, versionString, platform = 'IOS', releaseType = 'MANUAL') {
    const body = {
      data: {
        type: 'appStoreVersions',
        attributes: {
          platform,
          versionString,
          releaseType,
        },
        relationships: {
          app: {
            data: {
              type: 'apps',
              id: appId,
            },
          },
        },
      },
    };
    const res = await this.request('/v1/appStoreVersions', {
      method: 'POST',
      body,
    });
    return res.data;
  }

  async updateAppVersion(versionId, attributes = {}) {
    const body = {
      data: {
        type: 'appStoreVersions',
        id: versionId,
        attributes,
      },
    };
    const res = await this.request(`/v1/appStoreVersions/${versionId}`, {
      method: 'PATCH',
      body,
    });
    return res.data;
  }

  // --- Version Localizations (Metadata: Description, Keywords, WhatsNew, etc.) ---
  async getVersionLocalizations(versionId) {
    const res = await this.request(`/v1/appStoreVersions/${versionId}/appStoreVersionLocalizations`);
    return res.data || [];
  }

  async createVersionLocalization(versionId, locale, attributes = {}) {
    const body = {
      data: {
        type: 'appStoreVersionLocalizations',
        attributes: {
          locale,
          ...attributes,
        },
        relationships: {
          appStoreVersion: {
            data: {
              type: 'appStoreVersions',
              id: versionId,
            },
          },
        },
      },
    };
    const res = await this.request('/v1/appStoreVersionLocalizations', {
      method: 'POST',
      body,
    });
    return res.data;
  }

  async updateVersionLocalization(localizationId, attributes = {}) {
    const body = {
      data: {
        type: 'appStoreVersionLocalizations',
        id: localizationId,
        attributes,
      },
    };
    const res = await this.request(`/v1/appStoreVersionLocalizations/${localizationId}`, {
      method: 'PATCH',
      body,
    });
    return res.data;
  }

  async deleteVersionLocalization(localizationId) {
    return await this.request(`/v1/appStoreVersionLocalizations/${localizationId}`, {
      method: 'DELETE',
    });
  }

  // --- App Info & Localizations (App Name, Subtitle, Privacy Policy URL) ---
  async getAppInfos(appId) {
    const res = await this.request(`/v1/apps/${appId}/appInfos?include=appInfoLocalizations,primaryCategory,secondaryCategory`);
    return res;
  }

  async getAppInfoLocalizations(appInfoId) {
    const res = await this.request(`/v1/appInfos/${appInfoId}/appInfoLocalizations`);
    return res.data || [];
  }

  async updateAppInfoLocalization(appInfoLocalizationId, attributes = {}) {
    const body = {
      data: {
        type: 'appInfoLocalizations',
        id: appInfoLocalizationId,
        attributes,
      },
    };
    const res = await this.request(`/v1/appInfoLocalizations/${appInfoLocalizationId}`, {
      method: 'PATCH',
      body,
    });
    return res.data;
  }

  async updateAppCategories(appInfoId, primaryCategoryId, secondaryCategoryId = null) {
    const relationships = {
      primaryCategory: {
        data: { type: 'appCategories', id: primaryCategoryId },
      },
    };
    if (secondaryCategoryId) {
      relationships.secondaryCategory = {
        data: { type: 'appCategories', id: secondaryCategoryId },
      };
    }
    const body = {
      data: {
        type: 'appInfos',
        id: appInfoId,
        relationships,
      },
    };
    return await this.request(`/v1/appInfos/${appInfoId}`, {
      method: 'PATCH',
      body,
    });
  }

  // --- App Review Detail (Demo account, reviewer notes, contact) ---
  async getAppStoreReviewDetail(versionId) {
    const res = await this.request(`/v1/appStoreVersions/${versionId}/appStoreReviewDetail`);
    return res.data;
  }

  async createAppStoreReviewDetail(versionId, attributes = {}) {
    const body = {
      data: {
        type: 'appStoreReviewDetails',
        attributes,
        relationships: {
          appStoreVersion: {
            data: {
              type: 'appStoreVersions',
              id: versionId,
            },
          },
        },
      },
    };
    const res = await this.request('/v1/appStoreReviewDetails', {
      method: 'POST',
      body,
    });
    return res.data;
  }

  async updateAppStoreReviewDetail(reviewDetailId, attributes = {}) {
    const body = {
      data: {
        type: 'appStoreReviewDetails',
        id: reviewDetailId,
        attributes,
      },
    };
    const res = await this.request(`/v1/appStoreReviewDetails/${reviewDetailId}`, {
      method: 'PATCH',
      body,
    });
    return res.data;
  }

  // --- Screenshots ---
  async listScreenshotSets(localizationId) {
    const res = await this.request(
      `/v1/appStoreVersionLocalizations/${localizationId}/appScreenshotSets?include=appScreenshots`
    );
    return res;
  }

  async createScreenshotSet(localizationId, screenshotDisplayType) {
    const body = {
      data: {
        type: 'appScreenshotSets',
        attributes: {
          screenshotDisplayType,
        },
        relationships: {
          appStoreVersionLocalization: {
            data: {
              type: 'appStoreVersionLocalizations',
              id: localizationId,
            },
          },
        },
      },
    };
    const res = await this.request('/v1/appScreenshotSets', {
      method: 'POST',
      body,
    });
    return res.data;
  }

  async uploadScreenshot(screenshotSetId, filePath) {
    if (!fs.existsSync(filePath)) {
      throw new Error(`截图文件不存在: ${filePath}`);
    }

    const fileStats = fs.statSync(filePath);
    const fileName = path.basename(filePath);
    const fileBuffer = fs.readFileSync(filePath);

    // 1. Reserve screenshot asset in App Store Connect
    const reserveRes = await this.request('/v1/appScreenshots', {
      method: 'POST',
      body: {
        data: {
          type: 'appScreenshots',
          attributes: {
            fileName,
            fileSize: fileStats.size,
          },
          relationships: {
            appScreenshotSet: {
              data: {
                type: 'appScreenshotSets',
                id: screenshotSetId,
              },
            },
          },
        },
      },
    });

    const screenshotData = reserveRes.data;
    const screenshotId = screenshotData.id;
    const uploadOperations = screenshotData.attributes?.uploadOperations || [];

    // 2. Upload file parts
    for (const op of uploadOperations) {
      const partBuffer = fileBuffer.subarray(op.offset, op.offset + op.length);
      const headers = {};
      if (op.requestHeaders) {
        op.requestHeaders.forEach((h) => {
          headers[h.name] = h.value;
        });
      }

      const uploadResp = await fetch(op.url, {
        method: op.method,
        headers,
        body: partBuffer,
      });

      if (!uploadResp.ok) {
        throw new Error(`上传截图分块失败: HTTP ${uploadResp.status} ${uploadResp.statusText}`);
      }
    }

    // 3. Commit uploaded screenshot
    const commitRes = await this.request(`/v1/appScreenshots/${screenshotId}`, {
      method: 'PATCH',
      body: {
        data: {
          type: 'appScreenshots',
          id: screenshotId,
          attributes: {
            uploaded: true,
            sourceFileChecksum: require('crypto').createHash('md5').update(fileBuffer).digest('base64'),
          },
        },
      },
    });

    return commitRes.data;
  }

  async deleteScreenshot(screenshotId) {
    return await this.request(`/v1/appScreenshots/${screenshotId}`, {
      method: 'DELETE',
    });
  }

  // --- Builds & TestFlight ---
  async listBuilds(appId, limit = 20) {
    const res = await this.request(`/v1/apps/${appId}/builds?limit=${limit}&sort=-uploadedDate`);
    return res.data || [];
  }

  async setVersionBuild(versionId, buildId) {
    const body = {
      data: {
        type: 'builds',
        id: buildId,
      },
    };
    return await this.request(`/v1/appStoreVersions/${versionId}/relationships/build`, {
      method: 'PATCH',
      body,
    });
  }

  // --- Submission ---
  async submitAppStoreVersion(versionId) {
    // Attempt standard submission
    try {
      const body = {
        data: {
          type: 'appStoreVersionSubmissions',
          relationships: {
            appStoreVersion: {
              data: {
                type: 'appStoreVersions',
                id: versionId,
              },
            },
          },
        },
      };
      const res = await this.request('/v1/appStoreVersionSubmissions', {
        method: 'POST',
        body,
      });
      return res.data;
    } catch (err) {
      // If version requires Review Submission Item (newer workflow):
      throw err;
    }
  }

  async getAppStoreVersionSubmission(versionId) {
    const res = await this.request(`/v1/appStoreVersions/${versionId}/appStoreVersionSubmission`);
    return res.data;
  }

  // --- Customer Reviews ---
  async listCustomerReviews(appId, limit = 20) {
    const res = await this.request(`/v1/apps/${appId}/customerReviews?limit=${limit}&sort=-createdDate`);
    return res.data || [];
  }

  async respondToCustomerReview(reviewId, responseBody) {
    const body = {
      data: {
        type: 'customerReviewResponses',
        attributes: {
          responseBody,
        },
        relationships: {
          review: {
            data: {
              type: 'customerReviews',
              id: reviewId,
            },
          },
        },
      },
    };
    const res = await this.request('/v1/customerReviewResponses', {
      method: 'POST',
      body,
    });
    return res.data;
  }
}

module.exports = {
  AppStoreConnectClient,
};
