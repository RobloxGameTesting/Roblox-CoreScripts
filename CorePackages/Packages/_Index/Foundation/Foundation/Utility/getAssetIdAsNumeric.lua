local function getAssetIdAsNumeric(value)
	if typeof(value) == "number" then
		return value
	end

	local match = tonumber(value:match("(%d+)$"))
	if match then
		return match
	end
	return -1
end

return getAssetIdAsNumeric