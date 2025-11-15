class FacturasController < ApplicationController
  def create
    factura = create_service.call(factura_params.to_h.symbolize_keys)
    render json: factura, status: :created
  end

  def show
    factura = get_service.call(params[:id])
    render json: factura
  end

  def index
    facturas = list_service.call(
      fecha_inicio: params[:fechaInicio],
      fecha_fin: params[:fechaFin]
    )

    render json: facturas
  end

  private

  def factura_params
    permitted = [:cliente_id, :monto_total, :fecha_emision, :detalles]

    if params[:factura].is_a?(ActionController::Parameters)
      params.require(:factura).permit(*permitted)
    else
      params.permit(*permitted)
    end
  end

  def create_service
    @create_service ||= Facturas::CreateFactura.new
  end

  def get_service
    @get_service ||= Facturas::GetFactura.new
  end

  def list_service
    @list_service ||= Facturas::ListFacturas.new
  end
end
