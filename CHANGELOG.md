# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [0.0.1] - 2025-09-25

### Added

- Initial release of OidsVerifier gem
- OIDC backchannel logout token verification for Keycloak
- JWT signature validation using JWKS
- Support for Ruby 2.7.6 and Rails 5.2.6
- Comprehensive token validation (iss, aud, iat, exp, events, sid/sub)