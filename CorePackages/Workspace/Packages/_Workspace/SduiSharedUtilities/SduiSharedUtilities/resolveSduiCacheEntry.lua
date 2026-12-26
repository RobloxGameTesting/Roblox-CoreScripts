local SduiSharedUtilities = script:FindFirstAncestor("SduiSharedUtilities")
local parent = SduiSharedUtilities.Parent
local FFlagSduiAlwaysCacheWithIdentifier = require(parent.SharedFlags).FFlagSduiAlwaysCacheWithIdentifier

local function resolveSduiCacheEntry(items, p: string, p2: string?)
	if not items then
		return nil
	end
	local item = items[p2 or p]
	if item then
		return item
	end
	if p2 == nil then
		if FFlagSduiAlwaysCacheWithIdentifier then
			local foundItem
			for _, item2 in items do
				if foundItem ~= nil then
					return nil
				end
				foundItem = item2
			end
			return foundItem
		end
		for _, item2 in items do
			return item2
		end
	end
	return nil
end

return resolveSduiCacheEntry