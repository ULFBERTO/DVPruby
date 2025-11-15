require "time"

module Facturas
  class ListFacturas
    def initialize(repository: FacturaRepository.new, audit_client: AuditClient.new)
      @repository = repository
      @audit_client = audit_client
    end

    def call(fecha_inicio:, fecha_fin:)
      raise ArgumentError, "fechaInicio es requerida" if fecha_inicio.nil?
      raise ArgumentError, "fechaFin es requerida" if fecha_fin.nil?

      inicio = Time.iso8601(fecha_inicio.to_s)
      fin = Time.iso8601(fecha_fin.to_s)

      raise ArgumentError, "fechaFin debe ser mayor o igual a fechaInicio" if fin < inicio

      facturas = @repository.between_dates(inicio, fin)

      @audit_client.log(
        servicio_origen: "invoice_service",
        accion: "listar_facturas",
        id_relacionado: nil,
        datos_request: { fecha_inicio: fecha_inicio, fecha_fin: fecha_fin },
        datos_response: facturas.as_json
      )

      facturas
    end
  end
end
