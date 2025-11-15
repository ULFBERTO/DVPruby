module Facturas
  class FacturaValidator
    class ValidationError < StandardError; end

    def validate!(cliente_id:, monto_total:, fecha_emision:)
      errors = []

      errors << "cliente_id es obligatorio" if cliente_id.nil?
      errors << "monto_total debe ser mayor que 0" if monto_total.to_f <= 0

      begin
        Time.iso8601(fecha_emision.to_s)
      rescue ArgumentError
        errors << "fecha_emision inválida"
      end

      raise ValidationError, errors.join(", ") if errors.any?
    end
  end
end
