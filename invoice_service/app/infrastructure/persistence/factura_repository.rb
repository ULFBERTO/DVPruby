class FacturaRepository
  def create!(attributes)
    FacturaRecord.create!(attributes)
  end

  def find(id)
    FacturaRecord.find(id)
  end

  def between_dates(fecha_inicio, fecha_fin)
    FacturaRecord.where(fecha_emision: fecha_inicio..fecha_fin).order(:fecha_emision)
  end
end
