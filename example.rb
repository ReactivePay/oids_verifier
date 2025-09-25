# frozen_string_literal: true

# Пример использования OidsVerifier

require 'oids_verifier'

# Установите переменные окружения перед использованием:
# ENV['KEYCLOAK_BASE_URL'] = 'https://keycloak.example.com/auth'
# ENV['KEYCLOAK_ADMIN_REALM'] = 'core'
# ENV['KEYCLOAK_ADMIN_CLIENT_ID'] = 'core-admin'

# Пример проверки logout токена:
begin
  logout_token = 'your.jwt.token'
  payload = OidcVerifier.verify_logout_token!(logout_token)
  puts 'Токен верифицирован успешно!'
  puts "Payload: #{payload}"
rescue OidcVerifier::VerificationError => e
  puts "Ошибка верификации: #{e.message}"
end
