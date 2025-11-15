require "time"

module Facturas
  class CreateFactura
    def initialize(
      repository: FacturaRepository.new,
      customer_client: CustomerClient.new,
      audit_client: AuditClient.new,
      validator: FacturaValidator.new
    )
      @repository = repository
      @customer_client = customer_client
      @audit_client = audit_client
      @validator = validator
    end

    def call(params)
      @validator.validate!(
        cliente_id: params[:cliente_id],
        monto_total: params[:monto_total],
        fecha_emision: params[:fecha_emision]
      )

      @customer_client.ensure_cliente_exists!(params[:cliente_id])

      factura = @repository.create!(
        cliente_id: params[:cliente_id],
        monto_total: params[:monto_total],
        fecha_emision: params[:fecha_emision],
        detalles: params[:detalles]
      )

      @audit_client.log(
        servicio_origen: "invoice_service",
        accion: "crear_factura",
        id_relacionado: factura.id,
        datos_request: params,
        datos_response: factura.as_json
      )

      factura
    end
  end
end
