// Self-hosted settings for the GitLab runner. Renovate reads config.js from the
// project root. Repo-level rules stay in each repo's renovate.json.
// Credentials come from CI/CD variables so no secret is committed.
module.exports = {
  platform: 'gitlab',
  repositories: ['YOUR-GROUP/YOUR-PROJECT'],
  // Or scan a whole group instead of listing repositories:
  // autodiscover: true,
  // autodiscoverFilter: ['YOUR-GROUP/*'],
  onboarding: true,
  hostRules: [
    {
      hostType: 'docker',
      matchHost: 'cgr.dev',
      username: process.env.CGR_USERNAME,
      password: process.env.CGR_PASSWORD,
    },
  ],
};
