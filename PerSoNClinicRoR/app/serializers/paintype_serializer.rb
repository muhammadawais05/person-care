class PaintypeSerializer < ActiveModel::Serializer
  attributes :id,:pain_type,:description,:pain_type_es
  # has_one :pain_type
end
