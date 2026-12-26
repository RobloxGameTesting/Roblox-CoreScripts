local SduiSharedUtilities = script:FindFirstAncestor("SduiSharedUtilities")
local parent = SduiSharedUtilities.Parent
local Cryo = require(parent.Cryo)

local function accumulateSduiCacheSubEntries(items, options)
	local joined = Cryo.Dictionary.join(options or {}, {})
	for k, item in items do
		local entry = joined[k]
		joined[k] = if entry then Cryo.Dictionary.join(entry, item) else item
	end
	return joined
end

return accumulateSduiCacheSubEntries