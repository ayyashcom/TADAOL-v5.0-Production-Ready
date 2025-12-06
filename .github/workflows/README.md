# TADAOL CI/CD Pipeline

## Overview
هذا الـ pipeline يقوم بأتمتة عملية Build, Test, and Deploy لنظام TADAOL.

## Triggers
- **Push to main**: تشغيل build, test, deploy
- **Pull Request**: تشغيل build, test فقط

## Jobs

### 1. Build & Test
- **Backend (.NET 9)**:
  - Restore dependencies
  - Build in Release mode
  - Run unit & integration tests
  - Collect code coverage

- **Frontend (React/TypeScript)**:
  - Install dependencies
  - Run tests with coverage
  - Build production bundle

### 2. Deploy (main branch only)
- Deploy to staging/production
- Apply Kubernetes manifests
- Health check verification
- Success notification

## Usage

### Manual Trigger
```bash
git push origin main
```

### Monitor Pipeline
1. Go to GitHub Actions tab
2. Click on the latest workflow run
3. View logs and artifacts

## Artifacts
- **Backend**: Published API binaries
- **Frontend**: Built React application

## Environment Variables
Configure in GitHub repository settings:
- `DOCKER_REGISTRY_URL`
- `KUBE_CONFIG`
- `SENTRY_DSN`
- `TELEGRAM_BOT_TOKEN`

## Troubleshooting
- **Build failures**: Check dependency versions
- **Test failures**: Review test logs
- **Deploy failures**: Check K8s configuration

## Next Steps
1. Configure cloud provider credentials
2. Set up container registry
3. Configure monitoring alerts
4. Add rollback strategies
