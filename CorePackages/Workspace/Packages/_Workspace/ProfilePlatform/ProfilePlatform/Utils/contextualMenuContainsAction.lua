local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local Types = require(ProfilePlatform.Components.CTARow.Types)
local Enums = require(ProfilePlatform.Common.Enums)

local function contextualMenuContainsAction(items, id): boolean
	if not items then
		return false
	end
	for _, item in items do
		for _, item2 in item.items do
			if item2.id == id then
				return true
			end
		end
	end
	return false
end

return contextualMenuContainsAction