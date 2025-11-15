class ApplicationController < ActionController::API
  rescue_from ActiveRecord::RecordNotFound do
    render json: { error: "Registro no encontrado" }, status: :not_found
  end

  rescue_from Facturas::FacturaValidator::ValidationError do |e|
    render json: { error: e.message }, status: :unprocessable_entity
  end

  rescue_from "CustomerClient::ClienteNoEncontrado" do |e|
    render json: { error: e.message }, status: :unprocessable_entity
  end
end
