class AuditoriaController < ApplicationController
  def show
    factura_id = params[:factura_id]
    eventos = EventoAuditoria.where(id_relacionado: factura_id).order_by(timestamp: :asc)

    render json: eventos
  end
end
