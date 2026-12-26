local function extractFieldsFromGameEntry(p)
	if not p then
		return {}
	end

	local universeId = p.universeId
	local placeId = p.placeId

	return {
		universeId = universeId,
		placeId = placeId,
	}
end

return { extractFieldsFromGameEntry = extractFieldsFromGameEntry }