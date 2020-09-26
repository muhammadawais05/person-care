class LibrarySerializer < ActiveModel::Serializer
  attributes :id, :title, :author, :description, :cover, :item, :link_url, :uploaded_by
end
