class EventosController < ApplicationController
  def create
    evento = EventoAuditoria.new(evento_params.merge(timestamp: Time.current))

    if evento.save
      render json: evento, status: :created
    else
      render json: { errors: evento.errors.full_messages }, status: :unprocessable_entity
    end
  end

  private

  def evento_params
    params.permit(:servicio_origen, :accion, :timestamp, :id_relacionado, datos_request: {}, datos_response: {})
  end
end
