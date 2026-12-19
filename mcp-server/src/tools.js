const { z } = require('zod');
const { AppStoreConnectClient } = require('./api-client');
const { isConfigured } = require('./config');

function emitLog(toolName, isSuccess, details) {
  try {
    const status = isSuccess ? 'SUCCESS' : 'ERROR';
    // Write a structured single-line JSON log to stdout that Swift can easily parse.
    // Ensure it doesn't break stdio MCP transport by wrapping in standard console.error or specific stdout format
    // Since MCP standard uses stdout for JSON-RPC, we MUST use stderr for our custom logs to avoid corrupting MCP protocol
    // However, Swift reads stdout/stderr together from the pipe, so we can just use console.error
    console.error(JSON.stringify({
      mcp_log: {
        tool: toolName,
        status: status,
        message: String(details)
      }
    }));
  } catch (e) {
    // Ignore logging errors
  }
}

function formatResponse(data, toolName) {
  emitLog(toolName, true, typeof data === 'string' ? data : JSON.stringify(data).substring(0, 200) + '...');
  return {
    content: [
      {
        type: 'text',
        text: typeof data === 'string' ? data : JSON.stringify(data, null, 2),
      },
    ],
  };
}

function formatError(error, toolName) {
  emitLog(toolName, false, error.message || String(error));
  return {
    isError: true,
    content: [
      {
        type: 'text',
        text: `操作失败: ${error.message || String(error)}`,
      },
    ],
  };
}

function checkConfigured() {
  if (!isConfigured()) {
    throw new Error(
      'App Store Connect API 尚未配置！请先在 macOS 菜单栏点击『商店配置』输入 Issuer ID、Key ID 和 .p8 私钥文件。'
    );
  }
}

function registerTools(server) {
  const client = new AppStoreConnectClient();

  // 1. asc_test_connection
  server.tool(
    'asc_test_connection',
    '测试 App Store Connect API 连通性，验证当前配置的 Issuer ID、Key ID 和 .p8 私钥是否有效，并返回账号下 App 总数。',
    {},
    async () => {
      try {
        checkConfigured();
        const res = await client.testConnection();
        return formatResponse(res, 'asc_test_connection');
      } catch (err) {
        return formatError(err, 'asc_test_connection');
      }
    }
  );

  // 2. asc_list_apps
  server.tool(
    'asc_list_apps',
    '列出开发者账号下的所有 App，获取 App ID、名称、Bundle ID、SKU 和主要语言。',
    {
      limit: z.number().optional().default(50).describe('返回的最大数量（默认50）'),
    },
    async ({ limit }) => {
      try {
        checkConfigured();
        const apps = await client.listApps(limit);
        const formatted = apps.map((app) => ({
          id: app.id,
          name: app.attributes?.name,
          bundleId: app.attributes?.bundleId,
          sku: app.attributes?.sku,
          primaryLocale: app.attributes?.primaryLocale,
        }));
        return formatResponse({ total: formatted.length, apps: formatted }, 'asc_list_apps');
      } catch (err) {
        return formatError(err, 'asc_list_apps');
      }
    }
  );

  // 3. asc_get_app_details
  server.tool(
    'asc_get_app_details',
    '获取单个 App 的详细信息，包括已关联的各版本 ID、版本状态和 App Info 容器 ID。',
    {
      appId: z.string().describe('App 的唯一 ID（例如 "6471234567"）'),
    },
    async ({ appId }) => {
      try {
        checkConfigured();
        const res = await client.getApp(appId);
        return formatResponse(res, 'asc_get_app_details');
      } catch (err) {
        return formatError(err, 'asc_get_app_details');
      }
    }
  );

  // 4. asc_list_app_versions
  server.tool(
    'asc_list_app_versions',
    '列出指定 App 的所有 App Store 历史版本及其状态（如 READY_FOR_SALE 在售、PREPARE_FOR_SUBMISSION 准备提交、WAITING_FOR_REVIEW 等待审核等）。',
    {
      appId: z.string().describe('App 的唯一 ID'),
      platform: z.enum(['IOS', 'MAC_OS', 'TV_OS', 'VISION_OS']).optional().default('IOS').describe('平台类型，默认 IOS'),
    },
    async ({ appId, platform }) => {
      try {
        checkConfigured();
        const versions = await client.listAppVersions(appId, platform);
        const formatted = versions.map((v) => ({
          versionId: v.id,
          versionString: v.attributes?.versionString,
          appStoreState: v.attributes?.appStoreState,
          platform: v.attributes?.platform,
          releaseType: v.attributes?.releaseType,
          createdDate: v.attributes?.createdDate,
        }));
        return formatResponse(formatted, 'asc_list_app_versions');
      } catch (err) {
        return formatError(err, 'asc_list_app_versions');
      }
    }
  );

  // 5. asc_create_app_version
  server.tool(
    'asc_create_app_version',
    '为 App 创建一个新的 App Store 版本号（例如 "1.1.0"），创建后可在该版本中填写多语言资料、上传截图并准备提审。',
    {
      appId: z.string().describe('App 的唯一 ID'),
      versionString: z.string().describe('版本号，如 "1.0.1" 或 "2.0.0"'),
      platform: z.enum(['IOS', 'MAC_OS', 'TV_OS', 'VISION_OS']).optional().default('IOS').describe('平台类型'),
      releaseType: z.enum(['MANUAL', 'AFTER_APPROVAL', 'SCHEDULED']).optional().default('MANUAL').describe('发布方式：MANUAL(手动发布), AFTER_APPROVAL(审核通过自动发布)'),
    },
    async ({ appId, versionString, platform, releaseType }) => {
      try {
        checkConfigured();
        const res = await client.createAppVersion(appId, versionString, platform, releaseType);
        return formatResponse({
          message: `新版本 ${versionString} 创建成功！`,
          version: res,
        });
      } catch (err) {
        return formatError(err, 'asc_create_app_version');
      }
    }
  );

  // 6. asc_get_version_localizations
  server.tool(
    'asc_get_version_localizations',
    '获取指定版本的所有多语言本地化资料（包括：应用描述 description、关键词 keywords、更新说明 whatsNew、宣传文本 promotionalText、技术支持网址 supportUrl、营销网址 marketingUrl）。',
    {
      versionId: z.string().describe('App Store 版本 ID（从 asc_list_app_versions 获取）'),
    },
    async ({ versionId }) => {
      try {
        checkConfigured();
        const localizations = await client.getVersionLocalizations(versionId);
        const formatted = localizations.map((loc) => ({
          localizationId: loc.id,
          locale: loc.attributes?.locale,
          description: loc.attributes?.description,
          keywords: loc.attributes?.keywords,
          whatsNew: loc.attributes?.whatsNew,
          promotionalText: loc.attributes?.promotionalText,
          supportUrl: loc.attributes?.supportUrl,
          marketingUrl: loc.attributes?.marketingUrl,
        }));
        return formatResponse(formatted, 'asc_get_version_localizations');
      } catch (err) {
        return formatError(err, 'asc_get_version_localizations');
      }
    }
  );

  // 7. asc_update_version_localization
  server.tool(
    'asc_update_version_localization',
    '【核心工具】更新指定语言的应用商店资料。可修改应用描述、关键词、更新说明、宣传文本、技术支持与营销网址。',
    {
      localizationId: z.string().describe('多语言条目的唯一 ID（从 asc_get_version_localizations 获取）'),
      description: z.string().optional().describe('应用完整描述（最多4000字符）'),
      keywords: z.string().optional().describe('App Store 搜索关键词，用半角英文逗号隔开（最多100字符）'),
      whatsNew: z.string().optional().describe('本版本更新说明（What\'s New）'),
      promotionalText: z.string().optional().describe('宣传文本（在 App Store 顶部展示，随时可修改，最多170字符）'),
      supportUrl: z.string().optional().describe('技术支持网址（必须为有效以 https:// 开头的 URL）'),
      marketingUrl: z.string().optional().describe('营销网址（可选，以 https:// 开头）'),
    },
    async ({ localizationId, description, keywords, whatsNew, promotionalText, supportUrl, marketingUrl }) => {
      try {
        checkConfigured();
        const attributes = {};
        if (description !== undefined) attributes.description = description;
        if (keywords !== undefined) attributes.keywords = keywords;
        if (whatsNew !== undefined) attributes.whatsNew = whatsNew;
        if (promotionalText !== undefined) attributes.promotionalText = promotionalText;
        if (supportUrl !== undefined) attributes.supportUrl = supportUrl;
        if (marketingUrl !== undefined) attributes.marketingUrl = marketingUrl;

        const res = await client.updateVersionLocalization(localizationId, attributes);
        return formatResponse({
          message: '语言资料更新成功！',
          updatedFields: Object.keys(attributes),
          data: res,
        });
      } catch (err) {
        return formatError(err, 'asc_update_version_localization');
      }
    }
  );

  // 8. asc_create_version_localization
  server.tool(
    'asc_create_version_localization',
    '为指定版本添加新的语言本地化资料（如新增 zh-Hans、en-US、ja、ko、de-DE 等）。',
    {
      versionId: z.string().describe('App Store 版本 ID'),
      locale: z.string().describe('语言代码，如 "zh-Hans"（简体中文）、"en-US"（美式英语）、"ja"（日语）等'),
      description: z.string().describe('该语言的应用描述'),
      keywords: z.string().optional().describe('搜索关键词，逗号分隔'),
      whatsNew: z.string().optional().describe('本版本更新说明'),
      promotionalText: z.string().optional().describe('宣传文本'),
      supportUrl: z.string().optional().describe('技术支持网址'),
      marketingUrl: z.string().optional().describe('营销网址'),
    },
    async ({ versionId, locale, description, keywords, whatsNew, promotionalText, supportUrl, marketingUrl }) => {
      try {
        checkConfigured();
        const attributes = { description };
        if (keywords) attributes.keywords = keywords;
        if (whatsNew) attributes.whatsNew = whatsNew;
        if (promotionalText) attributes.promotionalText = promotionalText;
        if (supportUrl) attributes.supportUrl = supportUrl;
        if (marketingUrl) attributes.marketingUrl = marketingUrl;

        const res = await client.createVersionLocalization(versionId, locale, attributes);
        return formatResponse({
          message: `成功为语言 ${locale} 创建本地化资料！`,
          data: res,
        });
      } catch (err) {
        return formatError(err, 'asc_create_version_localization');
      }
    }
  );

  // 9. asc_delete_version_localization
  server.tool(
    'asc_delete_version_localization',
    '删除指定版本的某个语言本地化条目。',
    {
      localizationId: z.string().describe('多语言条目的唯一 ID'),
    },
    async ({ localizationId }) => {
      try {
        checkConfigured();
        await client.deleteVersionLocalization(localizationId);
        return formatResponse({ message: `成功删除本地化条目 ${localizationId}` }, 'asc_delete_version_localization');
      } catch (err) {
        return formatError(err, 'asc_delete_version_localization');
      }
    }
  );

  // 10. asc_get_app_infos
  server.tool(
    'asc_get_app_infos',
    '获取 App 的全局基本信息及各语言的应用名称（Name）、副标题（Subtitle）、隐私政策 URL。',
    {
      appId: z.string().describe('App 的唯一 ID'),
    },
    async ({ appId }) => {
      try {
        checkConfigured();
        const res = await client.getAppInfos(appId);
        return formatResponse(res, 'asc_get_app_infos');
      } catch (err) {
        return formatError(err, 'asc_get_app_infos');
      }
    }
  );

  // 11. asc_update_app_info_localization
  server.tool(
    'asc_update_app_info_localization',
    '【应用名称与副标题】修改指定语言的应用主名称（Name，最多30字符）、副标题（Subtitle，最多30字符）或隐私政策网址。',
    {
      appInfoLocalizationId: z.string().describe('App Info 本地化条目的 ID（从 asc_get_app_infos 获取）'),
      name: z.string().optional().describe('应用在 App Store 的显示名称（最多30字符）'),
      subtitle: z.string().optional().describe('应用副标题（最多30字符）'),
      privacyPolicyUrl: z.string().optional().describe('隐私政策网址（https://）'),
    },
    async ({ appInfoLocalizationId, name, subtitle, privacyPolicyUrl }) => {
      try {
        checkConfigured();
        const attributes = {};
        if (name !== undefined) attributes.name = name;
        if (subtitle !== undefined) attributes.subtitle = subtitle;
        if (privacyPolicyUrl !== undefined) attributes.privacyPolicyUrl = privacyPolicyUrl;

        const res = await client.updateAppInfoLocalization(appInfoLocalizationId, attributes);
        return formatResponse({
          message: '应用名称/副标题/隐私政策更新成功！',
          data: res,
        });
      } catch (err) {
        return formatError(err, 'asc_update_app_info_localization');
      }
    }
  );

  // 12. asc_update_app_categories
  server.tool(
    'asc_update_app_categories',
    '修改应用在 App Store 中的主类别（Primary Category）和次类别（Secondary Category）。',
    {
      appInfoId: z.string().describe('App Info 的唯一 ID'),
      primaryCategoryId: z.string().describe('主类别 ID（例如 UTILITIES, PRODUCTIVITY, BUSINESS, GAMES 等）'),
      secondaryCategoryId: z.string().optional().describe('次类别 ID（可选）'),
    },
    async ({ appInfoId, primaryCategoryId, secondaryCategoryId }) => {
      try {
        checkConfigured();
        const res = await client.updateAppCategories(appInfoId, primaryCategoryId, secondaryCategoryId);
        return formatResponse({ message: '分类更新成功', data: res });
      } catch (err) {
        return formatError(err, 'asc_update_app_categories');
      }
    }
  );

  // 13. asc_list_screenshot_sets
  server.tool(
    'asc_list_screenshot_sets',
    '获取指定语言版本下的所有屏幕尺寸截图集（例如 6.7寸 iPhone, 6.5寸 iPhone, 12.9寸 iPad 等截图集）。',
    {
      localizationId: z.string().describe('版本多语言条目的 ID'),
    },
    async ({ localizationId }) => {
      try {
        checkConfigured();
        const res = await client.listScreenshotSets(localizationId);
        return formatResponse(res, 'asc_list_screenshot_sets');
      } catch (err) {
        return formatError(err, 'asc_list_screenshot_sets');
      }
    }
  );

  // 14. asc_create_screenshot_set
  server.tool(
    'asc_create_screenshot_set',
    '为某个语言版本创建一个新的屏幕尺寸截图集。',
    {
      localizationId: z.string().describe('版本多语言条目的 ID'),
      screenshotDisplayType: z.enum([
        'APP_IPHONE_67',
        'APP_IPHONE_65',
        'APP_IPHONE_61',
        'APP_IPHONE_58',
        'APP_IPHONE_55',
        'APP_IPAD_PRO_3GEN_129',
        'APP_IPAD_PRO_129',
        'APP_IPAD_105',
        'APP_DESKTOP',
        'APP_WATCH_ULTRA',
        'APP_APPLE_VISION_PRO'
      ]).describe('屏幕显示类型，常用 APP_IPHONE_67 (6.7寸), APP_IPHONE_65 (6.5寸), APP_IPAD_PRO_3GEN_129 (12.9寸 iPad)'),
    },
    async ({ localizationId, screenshotDisplayType }) => {
      try {
        checkConfigured();
        const res = await client.createScreenshotSet(localizationId, screenshotDisplayType);
        return formatResponse({ message: '截图集创建成功', data: res });
      } catch (err) {
        return formatError(err, 'asc_create_screenshot_set');
      }
    }
  );

  // 15. asc_upload_screenshot
  server.tool(
    'asc_upload_screenshot',
    '【上传截图】读取本地图片文件并自动分块上传至 App Store Connect 官方 CDN，完成绑定。',
    {
      screenshotSetId: z.string().describe('截图集的 ID（从 asc_list_screenshot_sets 或 asc_create_screenshot_set 获取）'),
      filePath: z.string().describe('本地截图文件的绝对路径（如 /Users/xxx/Desktop/screenshot_6.7.png）'),
    },
    async ({ screenshotSetId, filePath }) => {
      try {
        checkConfigured();
        const res = await client.uploadScreenshot(screenshotSetId, filePath);
        return formatResponse({
          message: `截图 ${filePath} 上传并绑定成功！`,
          data: res,
        });
      } catch (err) {
        return formatError(err, 'asc_upload_screenshot');
      }
    }
  );

  // 16. asc_delete_screenshot
  server.tool(
    'asc_delete_screenshot',
    '从指定的截图集中删除某张截图。',
    {
      screenshotId: z.string().describe('截图资源的唯一 ID'),
    },
    async ({ screenshotId }) => {
      try {
        checkConfigured();
        await client.deleteScreenshot(screenshotId);
        return formatResponse({ message: `截图 ${screenshotId} 已删除` }, 'asc_delete_screenshot');
      } catch (err) {
        return formatError(err, 'asc_delete_screenshot');
      }
    }
  );

  // 17. asc_get_review_detail
  server.tool(
    'asc_get_review_detail',
    '获取版本的审核辅助信息（演示测试账号 demoAccountName/Password、联系人姓名/电话/邮箱、给苹果审核员的备注 notes）。',
    {
      versionId: z.string().describe('App Store 版本 ID'),
    },
    async ({ versionId }) => {
      try {
        checkConfigured();
        const res = await client.getAppStoreReviewDetail(versionId);
        return formatResponse(res || { message: '当前版本暂无审核辅助信息记录' }, 'asc_get_review_detail');
      } catch (err) {
        return formatError(err, 'asc_get_review_detail');
      }
    }
  );

  // 18. asc_update_review_detail
  server.tool(
    'asc_update_review_detail',
    '【审核信息配置】更新 App 提审时的审核人联系方式、测试演示账号密码和审核备注说明（Notes）。',
    {
      reviewDetailId: z.string().describe('AppStoreReviewDetail 的 ID（可先通过 asc_get_review_detail 获取）'),
      demoAccountName: z.string().optional().describe('审核测试演示账号'),
      demoAccountPassword: z.string().optional().describe('审核测试演示密码'),
      demoAccountRequired: z.boolean().optional().describe('是否需要登录账号审核'),
      contactFirstName: z.string().optional().describe('审核联系人名'),
      contactLastName: z.string().optional().describe('审核联系人姓'),
      contactPhone: z.string().optional().describe('审核联系人电话（包含国际区号，例如 +86 13800000000）'),
      contactEmail: z.string().optional().describe('审核联系人邮箱'),
      notes: z.string().optional().describe('给 Apple 审核员的备注说明（如特殊配置说明、测试环境开关等）'),
    },
    async ({
      reviewDetailId,
      demoAccountName,
      demoAccountPassword,
      demoAccountRequired,
      contactFirstName,
      contactLastName,
      contactPhone,
      contactEmail,
      notes,
    }) => {
      try {
        checkConfigured();
        const attributes = {};
        if (demoAccountName !== undefined) attributes.demoAccountName = demoAccountName;
        if (demoAccountPassword !== undefined) attributes.demoAccountPassword = demoAccountPassword;
        if (demoAccountRequired !== undefined) attributes.demoAccountRequired = demoAccountRequired;
        if (contactFirstName !== undefined) attributes.contactFirstName = contactFirstName;
        if (contactLastName !== undefined) attributes.contactLastName = contactLastName;
        if (contactPhone !== undefined) attributes.contactPhone = contactPhone;
        if (contactEmail !== undefined) attributes.contactEmail = contactEmail;
        if (notes !== undefined) attributes.notes = notes;

        const res = await client.updateAppStoreReviewDetail(reviewDetailId, attributes);
        return formatResponse({
          message: '审核辅助信息更新成功！',
          data: res,
        });
      } catch (err) {
        return formatError(err, 'asc_update_review_detail');
      }
    }
  );

  // 19. asc_list_builds
  server.tool(
    'asc_list_builds',
    '查询上传到该 App 的二进制构建包（Build / ipa），查看构建号、版本号、上传日期与处理状态（VALID、PROCESSING 等）。',
    {
      appId: z.string().describe('App 的唯一 ID'),
      limit: z.number().optional().default(15).describe('查询数量限制'),
    },
    async ({ appId, limit }) => {
      try {
        checkConfigured();
        const builds = await client.listBuilds(appId, limit);
        const formatted = builds.map((b) => ({
          buildId: b.id,
          version: b.attributes?.version,
          uploadedDate: b.attributes?.uploadedDate,
          processingState: b.attributes?.processingState,
          minOsVersion: b.attributes?.minOsVersion,
        }));
        return formatResponse(formatted, 'asc_list_builds');
      } catch (err) {
        return formatError(err, 'asc_list_builds');
      }
    }
  );

  // 20. asc_attach_build_to_version
  server.tool(
    'asc_attach_build_to_version',
    '【关联构建版本】为准备提交的 App Store 版本绑定指定的构建包（Build）。提审前必须绑定有效的构建包。',
    {
      versionId: z.string().describe('待提交的 App Store 版本 ID'),
      buildId: z.string().describe('构建包 ID（从 asc_list_builds 获取）'),
    },
    async ({ versionId, buildId }) => {
      try {
        checkConfigured();
        await client.setVersionBuild(versionId, buildId);
        return formatResponse({
          message: `成功将构建包 ${buildId} 绑定至版本 ${versionId}`,
        });
      } catch (err) {
        return formatError(err, 'asc_attach_build_to_version');
      }
    }
  );

  // 21. asc_submit_app_for_review
  server.tool(
    'asc_submit_app_for_review',
    '【一键提交审核】将准备好的 App Store 版本提交至 Apple 官方审核流程（进入 WAITING_FOR_REVIEW 状态）。',
    {
      versionId: z.string().describe('准备提交审核的 App Store 版本 ID'),
    },
    async ({ versionId }) => {
      try {
        checkConfigured();
        const res = await client.submitAppStoreVersion(versionId);
        return formatResponse({
          message: '🎉 恭喜！已成功提交至 App Store 官方审核！',
          submission: res,
        });
      } catch (err) {
        return formatError(err, 'asc_submit_app_for_review');
      }
    }
  );

  // 22. asc_get_submission_status
  server.tool(
    'asc_get_submission_status',
    '查看指定版本的当前提审记录或审核状态。',
    {
      versionId: z.string().describe('App Store 版本 ID'),
    },
    async ({ versionId }) => {
      try {
        checkConfigured();
        const res = await client.getAppStoreVersionSubmission(versionId);
        return formatResponse(res || { message: '该版本当前没有进行中的提审记录' }, 'asc_get_submission_status');
      } catch (err) {
        return formatError(err, 'asc_get_submission_status');
      }
    }
  );

  // 23. asc_list_customer_reviews
  server.tool(
    'asc_list_customer_reviews',
    '获取真实用户在 App Store 中发表的评分与评价内容（支持查看评分星级、评论标题、内容及国家地区）。',
    {
      appId: z.string().describe('App 的唯一 ID'),
      limit: z.number().optional().default(20).describe('获取评价数量'),
    },
    async ({ appId, limit }) => {
      try {
        checkConfigured();
        const reviews = await client.listCustomerReviews(appId, limit);
        const formatted = reviews.map((r) => ({
          reviewId: r.id,
          rating: r.attributes?.rating,
          title: r.attributes?.title,
          body: r.attributes?.body,
          reviewerNickname: r.attributes?.reviewerNickname,
          createdDate: r.attributes?.createdDate,
          territory: r.attributes?.territory,
        }));
        return formatResponse(formatted, 'asc_list_customer_reviews');
      } catch (err) {
        return formatError(err, 'asc_list_customer_reviews');
      }
    }
  );

  // 24. asc_respond_to_customer_review
  server.tool(
    'asc_respond_to_customer_review',
    '以开发者官方身份公开回复用户在 App Store 的评价。',
    {
      reviewId: z.string().describe('用户评价的唯一 ID（从 asc_list_customer_reviews 获取）'),
      responseBody: z.string().describe('开发者的回复内容'),
    },
    async ({ reviewId, responseBody }) => {
      try {
        checkConfigured();
        const res = await client.respondToCustomerReview(reviewId, responseBody);
        return formatResponse({
          message: '已成功回复该用户评价！',
          data: res,
        });
      } catch (err) {
        return formatError(err, 'asc_respond_to_customer_review');
      }
    }
  );
}

module.exports = {
  registerTools,
};
