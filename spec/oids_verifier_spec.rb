# frozen_string_literal: true

require_relative 'spec_helper'

RSpec.describe OidcVerifier do
  let(:keycloak_base_url) { 'https://keycloak.example.com/auth' }
  let(:keycloak_realm) { 'core' }
  let(:keycloak_client_id) { 'core-admin' }
  let(:expected_issuer) { "#{keycloak_base_url}/realms/#{keycloak_realm}" }

  before do
    ENV['KEYCLOAK_BASE_URL'] = keycloak_base_url
    ENV['KEYCLOAK_ADMIN_REALM'] = keycloak_realm
    ENV['KEYCLOAK_ADMIN_CLIENT_ID'] = keycloak_client_id

    # Reset memoized variables
    OidcVerifier.instance_variable_set(:@discovery, nil)
    OidcVerifier.instance_variable_set(:@jwks_index, nil)
  end

  describe 'VERSION' do
    it 'has a version number' do
      expect(OidcVerifier::VERSION).not_to be nil
    end
  end

  describe '.verify_logout_token!' do
    context 'with empty token' do
      it 'raises VerificationError' do
        expect do
          OidcVerifier.verify_logout_token!('')
        end.to raise_error(OidcVerifier::VerificationError, 'empty logout_token')
      end
    end

    context 'with nil token' do
      it 'raises VerificationError' do
        expect do
          OidcVerifier.verify_logout_token!(nil)
        end.to raise_error(OidcVerifier::VerificationError, 'empty logout_token')
      end
    end
  end
end
