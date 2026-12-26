local parent = script.Parent.Parent

local Types = require(parent.util.Types)

return function(dict, key: string, byDict, p)
	if not byDict then
		if p.isServer then
			error(string.format("Failed to load texture data"))
		else
			return false
		end
	end

	local by = byDict[dict]
	if not by then
		local entry = dict[key]
		if not entry or entry == "" then
			return false
		elseif p.isServer then
			error(string.format("Failed to load texture data"))
		end
	end

	local entry = by[key]
	if not entry or not entry.instance then
		local entry2 = dict[key]
		if not entry2 or entry2 == "" then
			return false
		elseif p.isServer then
			error(string.format("Failed to load texture data"))
		else
			return false
		end
	end

	return true, entry.instance
end