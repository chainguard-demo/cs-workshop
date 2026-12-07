// Self-hosted settings for the workflow. Repo-level rules stay in each repo's renovate.json.
// Credentials come from environment variables so no secret is committed.
module.exports = {
  platform: 'github',
  repositories: ['YOUR-ORG/YOUR-REPO'],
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
