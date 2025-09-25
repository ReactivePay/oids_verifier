# frozen_string_literal: true

require 'json'
require 'net/http'
require 'uri'
require 'jwt'
require 'base64'
require 'openssl'
require_relative 'version'

module OidcVerifier
  class VerificationError < StandardError; end

  class << self
    # Проверяет токен выхода из системы (logout_token) от Keycloak.
    # Возвращает полезную нагрузку (payload) при успешной проверке.
    # Выбрасывает VerificationError при ошибке проверки.
    #
    # Проверки:
    # - Подпись JWT проверяется с использованием JWKS Keycloak
    # - iss (issuer) должен соответствовать указанному expected_issuer
    # - aud (audience) должен соответствовать указанному expected_audience
    # - iat (issued at) должен быть в пределах допустимого времени
    # - exp (expiration) должен быть в будущем (если verify_expiration: true)
    # - payload должен содержать событие backchannel-logout
    # - payload должен содержать sid или sub
    #
    # Параметры:
    # - logout_token: JWT токен для проверки
    # - expected_issuer: ожидаемый issuer (обязательный)
    # - expected_audience: ожидаемый audience (обязательный)
    # - verify_expiration: проверять ли срок действия токена (по умолчанию true)
    #
    # Пример использования:
    #   payload = OidcVerifier.verify_logout_token!(
    #     logout_token,
    #     expected_issuer: 'https://keycloak.example.com/realms/core',
    #     expected_audience: 'core-admin'
    #   )
    #
    # Для тестов (отключение проверки срока действия):
    #   payload = OidcVerifier.verify_logout_token!(
    #     logout_token,
    #     expected_issuer: issuer,
    #     expected_audience: audience,
    #     verify_expiration: false
    #   )
    def verify_logout_token!(logout_token, expected_issuer: nil, expected_audience: nil, verify_expiration: true)
      # expected_issuer ||= self.expected_issuer
      # expected_audience ||= self.expected_audience
      raise VerificationError, 'empty logout_token' if logout_token.to_s.strip.empty?

      payload = decode_and_verify_jwt(
        logout_token,
        expected_issuer: expected_issuer,
        expected_audience: expected_audience,
        verify_expiration: verify_expiration
      )
      validate_logout_event(payload)
      validate_session_identifiers(payload)

      payload
    rescue JWT::DecodeError => e
      raise VerificationError, "jwt: #{e.message}"
    end

    private

    def decode_and_verify_jwt(logout_token, expected_issuer:, expected_audience:, verify_expiration: true)
      header = JWT.decode(logout_token, nil, false).last
      kid = header['kid']

      jwk = jwks_index(expected_issuer)[kid]
      raise VerificationError, "no jwk for kid=#{kid}" unless jwk

      payload, = JWT.decode(
        logout_token,
        jwk_to_key(jwk),
        true,
        jwt_verification_options(
          expected_issuer: expected_issuer,
          expected_audience: expected_audience,
          verify_expiration: verify_expiration
        )
      )
      payload
    end

    def jwt_verification_options(expected_issuer:, expected_audience:, verify_expiration: true)
      {
        algorithm: 'RS256',
        verify_iat: true,
        verify_expiration: verify_expiration,
        iss: expected_issuer,
        verify_iss: true,
        aud: expected_audience,
        verify_aud: true
      }
    end

    # def expected_issuer
    #   "#{ENV.fetch('KEYCLOAK_BASE_URL')}/realms/#{ENV.fetch('KEYCLOAK_ADMIN_REALM', 'core')}"
    # end

    # def expected_audience
    #   ENV.fetch('KEYCLOAK_ADMIN_CLIENT_ID', 'core-admin')
    # end

    def validate_logout_event(payload)
      events = payload['events'] || {}
      return if events.key?('http://schemas.openid.net/event/backchannel-logout')

      raise VerificationError, 'no backchannel-logout event'
    end

    def validate_session_identifiers(payload)
      return unless payload['sid'].to_s.empty? && payload['sub'].to_s.empty?

      raise VerificationError, 'no sid or sub in logout token'
    end

    public

    def discovery(expected_issuer)
      @discovery ||= {}
      @discovery[expected_issuer] ||= begin
        url = "#{expected_issuer}/.well-known/openid-configuration"
        JSON.parse(Net::HTTP.get(URI(url)))
      end
    end

    def jwks_index(expected_issuer)
      @jwks_index ||= {}
      @jwks_index[expected_issuer] ||= begin
        jwks_uri = discovery(expected_issuer).fetch('jwks_uri')
        data = JSON.parse(Net::HTTP.get(URI(jwks_uri)))
        (data['keys'] || []).index_by { |k| k['kid'] }
      end
    end

    def jwk_to_key(jwk)
      # RSA
      raise VerificationError, "unsupported kty=#{jwk['kty']}" unless jwk['kty'] == 'RSA'

      n = urlsafe_base64_decode(jwk['n'])
      e = urlsafe_base64_decode(jwk['e'])
      key = OpenSSL::PKey::RSA.new
      key.set_key(OpenSSL::BN.new(n, 2), OpenSSL::BN.new(e, 2), nil)
      key
    end

    def urlsafe_base64_decode(str)
      str = str.tr('-_', '+/')
      str += '=' * ((4 - (str.length % 4)) % 4)
      Base64.decode64(str)
    end
  end
end
