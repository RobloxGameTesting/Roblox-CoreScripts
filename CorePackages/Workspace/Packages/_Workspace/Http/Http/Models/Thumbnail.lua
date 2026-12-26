local Thumbnail = {}

function Thumbnail.new()
	return {}
end

function Thumbnail.fromThumbnailData(data, size)
	local thumbnail = Thumbnail.new()

	thumbnail.universeId = tostring(data.targetId)
	thumbnail.state = data.state
	thumbnail.url = data.imageUrl
	thumbnail.size = size

	return thumbnail
end

function Thumbnail.isCompleteThumbnailData(data): boolean
	return type(data) == "table"
		and type(data.targetId) == "number"
		and type(data.state) == "string"
		and (type(data.imageUrl) == "string" or data.imageUrl == nil)
end

function Thumbnail.checkStateIsFinal(kind: string): boolean
	return kind ~= "Pending"
end

return Thumbnail