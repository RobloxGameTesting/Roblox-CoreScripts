local function hasPlatformFields(list): boolean
	return table.find(list, "names.platformName") ~= nil or table.find(list, "platformProfileId") ~= nil
end

local function normalizeProfiles(items, list)
	local hasIndex = table.find(list, "names.platformName") ~= nil
	local hasIndex2 = table.find(list, "platformProfileId") ~= nil
	if not hasIndex and not hasIndex2 then
		return items
	end
	local clones = {}
	for _, item in items do
		local clone = table.clone(item)
		if hasIndex then
			local clone2 = if type(item.names) == "table" then table.clone(item.names) else {}
			if type(clone2.platformName) ~= "string" then
				clone2.platformName = ""
			end
			clone.names = clone2
		end
		if hasIndex2 and type(clone.platformProfileId) ~= "string" then
			clone.platformProfileId = ""
		end
		table.insert(clones, clone)
	end
	return clones
end

return {
	hasPlatformFields = hasPlatformFields,
	normalizeProfiles = normalizeProfiles,
}