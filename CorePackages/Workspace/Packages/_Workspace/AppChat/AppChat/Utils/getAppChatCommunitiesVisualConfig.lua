local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local SharedFlags = require(parent.SharedFlags)
local GetFFlagUseCommunitiesTranslation = SharedFlags.GetFFlagUseCommunitiesTranslation

return function()
	local label = "CommonUI.Features.Label.sGroups"

	if GetFFlagUseCommunitiesTranslation() then
		label = "Feature.SocialTab.Label.Groups"
	end

	return {
		label = label,
		icon = "icons/menu/groups",
		iconLarge = "icons/menu/groups_large",
	}
end