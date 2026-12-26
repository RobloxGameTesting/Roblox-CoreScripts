local InExperienceShop = script:FindFirstAncestor("InExperienceShop")
local parent = InExperienceShop.Parent

return game:DefineFastFlag("EnableFreeTrialShopMenuBadge", false)
	and require(script.Parent.FFlagLuaAppEnableGamePassFreeTrials)
	and require(parent.SharedFlags).FFlagEnableCustomTextInMenuTrailingBadge