# OidsVerifier

A Ruby gem for verifying OIDC backchannel logout tokens from Keycloak with JWT signature validation.

## Installation

Add this line to your application's Gemfile:

```ruby
gem 'oids_verifier', git: 'https://gitlab.reactivepay.com/reactive-pay/oids_verifier/-/tree/develop'
```

And then execute:

    $ bundle install

Or install it yourself as:

    $ gem install oids_verifier

## Usage

### Environment Variables

Set the following environment variables:

```bash
KEYCLOAK_BASE_URL=https://keycloak.example.com/auth
KEYCLOAK_ADMIN_REALM=core
KEYCLOAK_ADMIN_CLIENT_ID=core-admin
```

### Basic Usage

```ruby
require 'oids_verifier'

begin
  payload = OidcVerifier.verify_logout_token!(logout_token)
  puts "Token is valid: #{payload}"
rescue OidcVerifier::VerificationError => e
  puts "Token verification failed: #{e.message}"
end
```

## Verification Process

The gem performs the following verifications:

- JWT signature verification using JWKS from Keycloak
- `iss` (issuer) validation against Keycloak settings
- `aud` (audience) validation against Keycloak settings  
- `iat` (issued at) time validation
- `exp` (expiration) time validation
- Presence of backchannel-logout event
- Presence of either `sid` or `sub` in payload

## Requirements

- Ruby >= 2.7.6
- Compatible with Rails 5.2.6+
- Server clocks should be synchronized with NTP for proper time validation

## Development

After checking out the repo, run `bin/setup` to install dependencies. Then, run `rake spec` to run the tests. You can also run `bin/console` for an interactive prompt that will allow you to experiment.

To install this gem onto your local machine, run `bundle exec rake install`. To release a new version, update the version number in `lib/version.rb`, and then run `bundle exec rake release`, which will create a git tag for the version, push git commits and the created tag, and push the `.gem` file to [rubygems.org](https://rubygems.org).

## Contributing

Bug reports and pull requests are welcome on GitHub at https://github.com/yourusername/oids_verifier.

## License

The gem is available as open source under the terms of the [MIT License](https://opensource.org/licenses/MIT).