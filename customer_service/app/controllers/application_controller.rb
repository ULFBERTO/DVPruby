class ApplicationController < ActionController::API
  rescue_from ActiveRecord::RecordNotFound do
    render json: { error: "Registro no encontrado" }, status: :not_found
  end
end
