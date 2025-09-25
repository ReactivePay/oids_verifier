# frozen_string_literal: true

# Пример использования OidsVerifier

require 'oids_verifier'

# Основное использование в production:
begin
  logout_token = 'your.jwt.token'
  expected_issuer = 'https://keycloak.example.com/realms/core'
  expected_audience = 'core-admin'

  payload = OidcVerifier.verify_logout_token!(
    logout_token,
    expected_issuer: expected_issuer,
    expected_audience: expected_audience
  )
  puts 'Токен верифицирован успешно!'
  puts "Payload: #{payload}"
rescue OidcVerifier::VerificationError => e
  puts "Ошибка верификации: #{e.message}"
end

# Использование в тестах (отключение проверки срока действия):
begin
  logout_token = 'your.expired.jwt.token'
  expected_issuer = 'https://keycloak.example.com/realms/core'
  expected_audience = 'core-admin'

  payload = OidcVerifier.verify_logout_token!(
    logout_token,
    expected_issuer: expected_issuer,
    expected_audience: expected_audience,
    verify_expiration: false  # Для тестов с просроченными токенами
  )
  puts 'Токен верифицирован успешно (без проверки срока действия)!'
  puts "Payload: #{payload}"
rescue OidcVerifier::VerificationError => e
  puts "Ошибка верификации: #{e.message}"
end
