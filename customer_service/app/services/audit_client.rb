require "net/http"
require "uri"
require "json"

class AuditClient
  def initialize(base_url: ENV.fetch("AUDIT_SERVICE_URL", "http://localhost:3003"))
    @base_url = base_url
  end

  def log(servicio_origen:, accion:, id_relacionado: nil, datos_request: {}, datos_response: {})
    uri = URI.join(@base_url, "/eventos")
    body = {
      servicio_origen: servicio_origen,
      accion: accion,
      timestamp: Time.now.utc.iso8601,
      id_relacionado: id_relacionado,
      datos_request: datos_request,
      datos_response: datos_response
    }

    http = Net::HTTP.new(uri.host, uri.port)
    http.use_ssl = uri.scheme == "https"
    request = Net::HTTP::Post.new(uri.path, "Content-Type" => "application/json")
    request.body = body.to_json
    http.request(request)
  rescue StandardError
    # No interrumpe el flujo principal si el servicio de auditoría falla
    nil
  end
end
