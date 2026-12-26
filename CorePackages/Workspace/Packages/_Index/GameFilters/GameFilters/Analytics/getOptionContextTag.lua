local GameFilters = script:FindFirstAncestor("GameFilters")

local parent = GameFilters.Parent
local DiscoveryTypes = require(parent.DiscoveryTypes)

return function(p, optionId: string?)
	if optionId == nil then
		return nil
	end

	for _, filterOption in p.filterOptions do
		if filterOption.optionId == optionId then
			if not filterOption.optionContextTag or filterOption.optionContextTag == "" then
				return nil
			end
			return filterOption.optionContextTag
		end
	end

	return nil
end