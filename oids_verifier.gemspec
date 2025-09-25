# frozen_string_literal: true

require_relative 'lib/version'

Gem::Specification.new do |spec|
  spec.name          = 'oids_verifier'
  spec.version       = OidcVerifier::VERSION
  spec.authors       = ['Your Name']
  spec.email         = ['your.email@example.com']

  spec.summary       = 'OIDC logout token verifier for Keycloak'
  spec.description   = 'A Ruby gem for verifying OIDC backchannel logout tokens from Keycloak ' \
                       'with JWT signature validation'
  spec.homepage      = 'https://github.com/yourusername/oids_verifier'
  spec.license       = 'MIT'
  spec.required_ruby_version = '>= 2.7.6'

  spec.metadata['allowed_push_host'] = 'https://rubygems.org'
  spec.metadata['homepage_uri'] = spec.homepage
  spec.metadata['source_code_uri'] = 'https://github.com/yourusername/oids_verifier'
  spec.metadata['changelog_uri'] = 'https://github.com/yourusername/oids_verifier/blob/main/CHANGELOG.md'

  # Specify which files should be added to the gem when it is released.
  spec.files = Dir['lib/**/*', 'bin/*', 'README.md', 'CHANGELOG.md', 'LICENSE.txt', 'Rakefile']
  spec.bindir        = 'exe'
  spec.executables   = spec.files.grep(%r{\Aexe/}) { |f| File.basename(f) }
  spec.require_paths = ['lib']

  # Dependencies
  spec.add_dependency 'jwt', '~> 2.2'

  spec.metadata['rubygems_mfa_required'] = 'true'
end
