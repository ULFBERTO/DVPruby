module Facturas
  class GetFactura
    def initialize(repository: FacturaRepository.new, audit_client: AuditClient.new)
      @repository = repository
      @audit_client = audit_client
    end

    def call(id)
      factura = @repository.find(id)

      @audit_client.log(
        servicio_origen: "invoice_service",
        accion: "consultar_factura",
        id_relacionado: factura.id,
        datos_request: { id: id },
        datos_response: factura.as_json
      )

      factura
    end
  end
end
