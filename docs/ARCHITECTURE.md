# Monorepo Structure

## Frontend
- Flutter app at repository root (`lib`, `android`, `ios`, ...)

## Backend
- Location: `backend/`
- Role: user/auth, learning progress, content API, gateway for ML features

## ML Server
- Location: `ml-server/`
- Role: pronunciation scoring, recommendation inference, model serving

## Shared
- Location: `shared/`
- Role: cross-service schemas/contracts

## Infra
- Location: `infra/`
- Role: local/dev deployment configs
