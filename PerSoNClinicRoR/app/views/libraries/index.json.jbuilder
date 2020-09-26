json.array!(@libraries) do |library|
  json.extract! library, :id, :title, :author, :description, :cover, :item, :link_url, :uploaded_by
  json.url library_url(library, format: :json)
end
