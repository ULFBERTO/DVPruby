require "net/http"
require "uri"
require "json"

class CustomerClient
  class ClienteNoEncontrado < StandardError; end

  def initialize(base_url: ENV.fetch("CUSTOMER_SERVICE_URL", "http://localhost:3001"))
    @base_url = base_url
  end

  def ensure_cliente_exists!(cliente_id)
    uri = URI.join(@base_url, "/clientes/#{cliente_id}")

    http = Net::HTTP.new(uri.host, uri.port)
    http.use_ssl = uri.scheme == "https"
    request = Net::HTTP::Get.new(uri.path, "Content-Type" => "application/json")
    response = http.request(request)

    return true if response.is_a?(Net::HTTPSuccess)

    raise ClienteNoEncontrado, "Cliente #{cliente_id} no existe"
  rescue StandardError
    raise ClienteNoEncontrado, "No se pudo validar el cliente #{cliente_id}"
  end
end
