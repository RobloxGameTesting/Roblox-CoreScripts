local function getGearAssetIdFromEquippedAssets(dict)
	local gearAssetId
	local entry = dict[tostring(Enum.AssetType.Gear.Value)]
	if entry then
		local key = next(entry)
		if key then
			gearAssetId = tonumber(key)
		end
	end
	return gearAssetId
end

return getGearAssetIdFromEquippedAssets