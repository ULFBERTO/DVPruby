class ClientesController < ApplicationController
  def create
    cliente = Cliente.new(cliente_params)

    if cliente.save
      audit_client.log(
        servicio_origen: "customer_service",
        accion: "crear_cliente",
        id_relacionado: cliente.id,
        datos_request: cliente_params.to_h,
        datos_response: cliente.as_json
      )

      render json: cliente, status: :created
    else
      render json: { errors: cliente.errors.full_messages }, status: :unprocessable_entity
    end
  end

  def show
    cliente = Cliente.find(params[:id])

    audit_client.log(
      servicio_origen: "customer_service",
      accion: "consultar_cliente",
      id_relacionado: cliente.id,
      datos_request: { id: cliente.id },
      datos_response: cliente.as_json
    )

    render json: cliente
  end

  def index
    clientes = Cliente.all
    render json: clientes
  end

  private

  def cliente_params
    params.permit(:nombre_razon_social, :identificacion, :correo, :direccion)
  end

  def audit_client
    @audit_client ||= AuditClient.new
  end
end
