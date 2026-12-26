local v = { candidateType = nil, protocol = nil, priority = nil, component = nil }

local function parseIceCandidate(text: string?)
	if text == nil or text == "" then
		return v
	end

	local candidateTypes = {}
	for candidateType in string.gmatch(text, "%S+") do
		table.insert(candidateTypes, candidateType)
	end

	local candidateType
	for i, candidateType2 in candidateTypes do
		if candidateType2 == "typ" then
			candidateType = candidateTypes[i + 1]
			break
		end
	end

	if candidateType == nil then
		return v
	end

	return {
		candidateType = candidateType,
		protocol = candidateTypes[3],
		priority = candidateTypes[4],
		component = candidateTypes[2],
	}
end

return parseIceCandidate