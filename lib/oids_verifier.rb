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
    # - iss (issuer) должен соответствовать настройкам Keycloak
    # - aud (audience) должен соответствовать настройкам Keycloak
    # - iat (issued at) должен быть в пределах допустимого времени
    # - exp (expiration) должен быть в будущем
    # - payload должен содержать событие backchannel-logout
    # - payload должен содержать sid или sub
    #
    # Пример использования:
    #   payload = OidcVerifier.verify_logout_token!(logout_token)
    #
    # Требования:
    # - ENV['KEYCLOAK_BASE_URL'] - базовый URL Keycloak, например "https://keycloak.example.com/auth"
    # - ENV['KEYCLOAK_ADMIN_REALM'] - реалм Keycloak, например "core"
    # - ENV['KEYCLOAK_ADMIN_CLIENT_ID'] - клиент ID, например "core-admin"
    # - Часы сервера должны быть синхронизированы с NTP для правильной проверки времени
    def verify_logout_token!(logout_token)
      raise VerificationError, 'empty logout_token' if logout_token.to_s.strip.empty?

      payload = decode_and_verify_jwt(logout_token)
      validate_logout_event(payload)
      validate_session_identifiers(payload)

      payload
    rescue JWT::DecodeError => e
      raise VerificationError, "jwt: #{e.message}"
    end

    private

    def decode_and_verify_jwt(logout_token)
      header = JWT.decode(logout_token, nil, false).last
      kid = header['kid']

      jwk = jwks_index[kid]
      raise VerificationError, "no jwk for kid=#{kid}" unless jwk

      payload, = JWT.decode(
        logout_token,
        jwk_to_key(jwk),
        true,
        jwt_verification_options
      )
      payload
    end

    def jwt_verification_options
      {
        algorithm: 'RS256',
        verify_iat: true,
        verify_expiration: true,
        iss: expected_issuer,
        verify_iss: true,
        aud: expected_audience,
        verify_aud: true
      }
    end

    def expected_issuer
      "#{ENV.fetch('KEYCLOAK_BASE_URL')}/realms/#{ENV.fetch('KEYCLOAK_ADMIN_REALM', 'core')}"
    end

    def expected_audience
      ENV.fetch('KEYCLOAK_ADMIN_CLIENT_ID', 'core-admin')
    end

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

    def discovery
      @discovery ||= begin
        url =
          "#{ENV.fetch('KEYCLOAK_BASE_URL')}/realms/#{ENV.fetch('KEYCLOAK_ADMIN_REALM',
                                                                'core')}/.well-known/openid-configuration"
        JSON.parse(Net::HTTP.get(URI(url)))
      end
    end

    def jwks_index
      @jwks_index ||= begin
        jwks_uri = discovery.fetch('jwks_uri')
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
