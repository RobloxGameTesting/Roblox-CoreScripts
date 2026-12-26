local function getUserIdsFromString(text: string)
	local parts = string.split(text, ",")

	local partSet = {}
	for _, part in parts do
		if tonumber(part) then
			partSet[part] = true
		end
	end

	return partSet
end

return getUserIdsFromString