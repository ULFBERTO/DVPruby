class EventoAuditoria
  include Mongoid::Document
  include Mongoid::Timestamps

  field :servicio_origen, type: String
  field :accion, type: String
  field :timestamp, type: Time
  field :datos_request, type: Hash
  field :datos_response, type: Hash
  field :id_relacionado, type: String
end
