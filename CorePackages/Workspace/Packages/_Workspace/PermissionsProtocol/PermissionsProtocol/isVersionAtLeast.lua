local function parseVersion(text: string)
	local result = {}
	for _, text2 in string.split(text, ".") do
		if string.match(text2, "^%d+$") == nil then
			return nil
		end
		table.insert(result, tonumber(text2))
	end
	return result
end

local function isVersionAtLeast(text: string, text2: string): boolean
	local version = parseVersion(text)
	local version2 = parseVersion(text2)
	if version == nil or version2 == nil then
		return false
	end

	for i = 1, math.max(#version, #version2) do
		local v = version[i] or 0
		local v2 = version2[i] or 0
		if v ~= v2 then
			return v > v2
		end
	end
	return true
end

return isVersionAtLeast