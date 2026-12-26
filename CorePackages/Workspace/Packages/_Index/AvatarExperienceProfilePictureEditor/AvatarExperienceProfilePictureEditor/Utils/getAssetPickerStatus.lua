local function getAssetPickerStatus(a: boolean, b: boolean): string
	if a then
		return "loading"
	end
	if b then
		return "error"
	end
	return "ready"
end

return getAssetPickerStatus