local parent = script.Parent.Parent

function isCreatorStoreAssetType(value: string): boolean
	if value == nil or type(value) ~= "string" then
		return false
	end

	local list = {
		"Model",
		"Plugin",
		"Audio",
		"Decal",
		"FontFamily",
		"MeshPart",
		"Video",
	}

	for _, item in list do
		if value == item then
			return true
		end
	end

	return false
end

return isCreatorStoreAssetType