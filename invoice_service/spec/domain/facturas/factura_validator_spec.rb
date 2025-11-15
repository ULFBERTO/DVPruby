require "rails_helper"

RSpec.describe Facturas::FacturaValidator do
  subject(:validator) { described_class.new }

  describe "#validate!" do
    it "es válido con datos correctos" do
      expect {
        validator.validate!(
          cliente_id: 1,
          monto_total: 100.50,
          fecha_emision: "2025-01-01T00:00:00Z"
        )
      }.not_to raise_error
    end

    it "falla si monto_total es <= 0" do
      expect {
        validator.validate!(
          cliente_id: 1,
          monto_total: 0,
          fecha_emision: "2025-01-01T00:00:00Z"
        )
      }.to raise_error(Facturas::FacturaValidator::ValidationError, /monto_total debe ser mayor que 0/)
    end

    it "falla si fecha_emision es inválida" do
      expect {
        validator.validate!(
          cliente_id: 1,
          monto_total: 10,
          fecha_emision: "fecha-invalida"
        )
      }.to raise_error(Facturas::FacturaValidator::ValidationError, /fecha_emision inválida/)
    end
  end
end
