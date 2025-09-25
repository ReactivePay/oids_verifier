# frozen_string_literal: true

require_relative 'spec_helper'

RSpec.describe OidcVerifier do
  let(:keycloak_base_url) { 'https://keycloak.example.com/auth' }
  let(:keycloak_realm) { 'core' }
  let(:keycloak_client_id) { 'core-admin' }
  let(:expected_issuer) { 'http://keycloak:8082/realms/core_manage' }
  let(:expected_audience) { 'core' }
  let(:valid_logout_token) { 'eyJhbGciOiJSUzI1NiIsInR5cCIgOiAibG9nb3V0K2p3dCIsImtpZCIgOiAib3JQLS1GY0JyQnppc1RWMUN2WEIzMmRmTFpJVGpjRVh5NEFaSFBFQWpyRSJ9.eyJleHAiOjE3NTg3MzYzNDksImlhdCI6MTc1ODczNjIyOSwianRpIjoiNDA2M2JhNjgtNTMzNi0wZGU3LTM2YjgtODVmOTE0OWVlZjA1IiwiaXNzIjoiaHR0cDovL2tleWNsb2FrOjgwODIvcmVhbG1zL2NvcmVfbWFuYWdlIiwiYXVkIjoiY29yZSIsInN1YiI6ImE4ZmRlZmMzLWY3MTEtNDliOC04ZTZkLTRiYzU0ODFiODljNCIsInR5cCI6IkxvZ291dCIsInNpZCI6ImUzYzIxNmFlLWM4OTUtNGU4ZC04ZTFjLTdhZTdmYzEwNmQ5YyIsImV2ZW50cyI6eyJodHRwOi8vc2NoZW1hcy5vcGVuaWQubmV0L2V2ZW50L2JhY2tjaGFubmVsLWxvZ291dCI6e30sInJldm9rZV9vZmZsaW5lX2FjY2VzcyI6dHJ1ZX19.0cOvuXuLnCZMEQp3PQA1LqVI14MlpdfDwFGURZzAohHKLwuqkZehEg5MiRFX8D97LExfPLcy4zPhVIl-zArcXJMJRRvyLiorLmqyFdffPX7SoeWRtqEErVsIzatb1LGxvrUX20ZPBWU7wQ2MeoZ5xYYY1pUoiLRAo3keWkUkw9789nDlxRRMBaoedG-3PN5oyH0rRKQrwhPKi7VyPvJtvDhzvOb-UQS8uT-SelQ9MDXDt326q-V3e2IvHKpn4ew1XYurS4WEgonexAELvenrxTSQjm8a2SIa3Xv5bn6t7BWs7WCxnwB8INobHvCvBTbdNHpJAul7XP0xRUy0wLfQxA' }
  let(:keycloack_jwks_response) do
    {
      "on1hi8Hpf8USN4esThxV7CAMw3GUZV-Old2KTspamFs"=>
        {"kid"=>"on1hi8Hpf8USN4esThxV7CAMw3GUZV-Old2KTspamFs",
        "kty"=>"RSA",
        "alg"=>"RSA-OAEP",
        "use"=>"enc",
        "x5c"=>
          ["MIIClzCCAX8CBgGYp/LCgTANBgkqhkiG9w0BAQsFADAPMQ0wCwYDVQQDDARjb3JlMB4XDTI1MDgxNDA5Mzc0MVoXDTM1MDgxNDA5MzkyMVowDzENMAsGA1UEAwwEY29yZTCCASIwDQYJKoZIhvcNAQEBBQADggEPADCCAQoCggEBAJgU5r/IzEO3e7ysMxmv65iXSH3yQLPCjkRopWvnuUGPop577xYQhzt+LJawRpcG+okWpsjnP6WazS0WebUkCV9xZLxuH+JVC5YFU93iR5/GR/qSnYues3hsEI2oM/4JhCxWIgk6SKWoZR02g6KL5qm5JrDgrZd3QSeIN8cK+iZmEnOCXMdWo0OXhns5F+3PKwSbm5VLGF5yD4Ke4XootHQkQmcs/u+EeDb8sn94BWsRcwUOTfEWuX0/Ij7dRN6tvwHTSUzjLuEv8UGSOEjp2TqHPq4tZaXVGrTXmiHEBFjRw6fzE1/daNz+cp/KJmriyAHasRcxQwQJ+kT/g2yrALsCAwEAATANBgkqhkiG9w0BAQsFAAOCAQEAPWHgZjiG9inFZA6o5mFOX68/o+WUDkX2oXXSPoPEQo3FELuYp/1mdJyqSN8+26QZ3Xj4ULhWZLnvF2ZgxPt/pW98NWF2qdcEfIFd0xe3c36kzh4KzC4nmmahkYxe1ncpa7rEmY/oKmQ2hqXia2jwSO2gGYWuZXBM6oBpIXaJWroOftfuCgKxsKvYFaIR1npZFBXZBXq78j1G/LphSNXFhq0s5elb7zy3ixVTPaoIkGF2oVLQUT8wUm+rSVxz98ecMFhJUzS9IcONLfBYi5n5yWkUeAb91yFjK9QjamFiEB7WCOUHiZbs+V7lpPG1FlmQg8GTyZF+fLCfCVeAV/2Erw=="],
        "x5t"=>"jqe0CnTPyqDt6ZeWGb3wDlYKyKU",
        "x5t#S256"=>"eHy0m4g6yRAtBROcmfhgl18dOg53fadXqevQpKk1atA",
        "n"=>
          "mBTmv8jMQ7d7vKwzGa_rmJdIffJAs8KORGila-e5QY-innvvFhCHO34slrBGlwb6iRamyOc_pZrNLRZ5tSQJX3FkvG4f4lULlgVT3eJHn8ZH-pKdi56zeGwQjagz_gmELFYiCTpIpahlHTaDoovmqbkmsOCtl3dBJ4g3xwr6JmYSc4Jcx1ajQ5eGezkX7c8rBJublUsYXnIPgp7heii0dCRCZyz-74R4Nvyyf3gFaxFzBQ5N8Ra5fT8iPt1E3q2_AdNJTOMu4S_xQZI4SOnZOoc-ri1lpdUatNeaIcQEWNHDp_MTX91o3P5yn8omauLIAdqxFzFDBAn6RP-DbKsAuw",
        "e"=>"AQAB"},
      "orP--FcBrBzisTV1CvXB32dfLZITjcEXy4AZHPEAjrE"=>
        {"kid"=>"orP--FcBrBzisTV1CvXB32dfLZITjcEXy4AZHPEAjrE",
        "kty"=>"RSA",
        "alg"=>"RS256",
        "use"=>"sig",
        "x5c"=>
          ["MIIClzCCAX8CBgGYp/LCNzANBgkqhkiG9w0BAQsFADAPMQ0wCwYDVQQDDARjb3JlMB4XDTI1MDgxNDA5Mzc0MVoXDTM1MDgxNDA5MzkyMVowDzENMAsGA1UEAwwEY29yZTCCASIwDQYJKoZIhvcNAQEBBQADggEPADCCAQoCggEBANh1XxuwbdjWtTIiQE5v1ZTB9n0VSzrBX0lgowlB4zR5hDSlylF2jLn0d46ddUtm5H8n9yaiiSPy9tSYeDe+oZ8Dm/GpkohXQGZG5A/uuCXhKOyrkOz0ilzEjoaE7LCYGQWtOo0osgwFPhhSEv7DEMKQ8Wl3UZrIp3TVsj3tsTExOCt1s47Cttwf/RA7G6zIVlFyBfsj378d9GZLlYyOO3ZmIErpWnBiylToLjajFC6RfHwoKtiMWJp89N6UD2sQlyoNcMy+KXDE9MU+NFieebjLG0+IO9rQ3i2cH02ooZU7J0dJXA8B4xtcd3YxxBKqU3u1WG2yuWaGmfN2EZa56rUCAwEAATANBgkqhkiG9w0BAQsFAAOCAQEAumPRfsw3UBxb0vo/wID1NaSrCe55rwmlN6IYOduO4CnoR4jqr97556pwLk4gpLSM7RQlWTRw+P40b0sxRV8ktEwxovAEHS++sClv7jIzDhaTnhvFmpz8E+EvzQ+8mmxOUOfxWfKTTCIPa5Ga/moEfoLYJU2BTVkkaCQl/5f1qyfxJdJ6Ft6DsUR9SqBhc2UnyxcyPZ1A9gHhXbM7tg/b27KmevY/b3R5goVGEzBUi7B3vhw2v55saQmDxGvG8M4szQ9QWcxa/b9wDhrw86DTZQhHGAaZWmlml39lZyPf6NvjF0l22NNrtvoG7DjoJhuGlFi3YIWa+S/5muKuQtIW0w=="],
        "x5t"=>"ZAFDpMUcWRd6kLr3ZWnw0_yhTQE",
        "x5t#S256"=>"cZWWKfnsSXfFM92MiunAujz6Hc8wz_QsTSxwT2DufqA",
        "n"=>
          "2HVfG7Bt2Na1MiJATm_VlMH2fRVLOsFfSWCjCUHjNHmENKXKUXaMufR3jp11S2bkfyf3JqKJI_L21Jh4N76hnwOb8amSiFdAZkbkD-64JeEo7KuQ7PSKXMSOhoTssJgZBa06jSiyDAU-GFIS_sMQwpDxaXdRmsindNWyPe2xMTE4K3WzjsK23B_9EDsbrMhWUXIF-yPfvx30ZkuVjI47dmYgSulacGLKVOguNqMULpF8fCgq2IxYmnz03pQPaxCXKg1wzL4pcMT0xT40WJ55uMsbT4g72tDeLZwfTaihlTsnR0lcDwHjG1x3djHEEqpTe7VYbbK5ZoaZ83YRlrnqtQ",
        "e"=>"AQAB"}
    }
  end

  before do
    ENV['KEYCLOAK_BASE_URL'] = keycloak_base_url
    ENV['KEYCLOAK_ADMIN_REALM'] = keycloak_realm
    ENV['KEYCLOAK_ADMIN_CLIENT_ID'] = keycloak_client_id

    # Reset memoized variables
    OidcVerifier.instance_variable_set(:@discovery, {expected_issuer => {'jwks_uri' => "#{expected_issuer}/protocol/openid-connect/certs"}})
    OidcVerifier.instance_variable_set(:@jwks_index, {expected_issuer => keycloack_jwks_response})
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
          OidcVerifier.verify_logout_token!(
            '',
            expected_issuer: expected_issuer,
            expected_audience: expected_audience,
            verify_expiration: false
          )
        end.to raise_error(OidcVerifier::VerificationError, 'empty logout_token')
      end
    end

    context 'with nil token' do
      it 'raises VerificationError' do
        expect do
          OidcVerifier.verify_logout_token!(
            nil,
            expected_issuer: expected_issuer,
            expected_audience: expected_audience,
            verify_expiration: false
          )
        end.to raise_error(OidcVerifier::VerificationError, 'empty logout_token')
      end
    end

    context 'with valid token' do
      it 'returns payload hash when verify_expiration is false' do
        expect do
          OidcVerifier.verify_logout_token!(
            valid_logout_token,
            expected_issuer: expected_issuer,
            expected_audience: expected_audience,
            verify_expiration: false
          )
        end.not_to raise_error
      end

      it 'uses verify_expiration: true by default' do
        # Этот тест проверяет, что по умолчанию verify_expiration = true
        # В данном случае токен просрочен, поэтому ожидаем ошибку
        expect do
          OidcVerifier.verify_logout_token!(
            valid_logout_token,
            expected_issuer: expected_issuer,
            expected_audience: expected_audience
          )
        end.to raise_error(OidcVerifier::VerificationError, /jwt: /)
      end
    end
  end
end
