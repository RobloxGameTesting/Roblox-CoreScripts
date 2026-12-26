local InExperienceSideSheet = script:FindFirstAncestor("InExperienceSideSheet")

local Constants = require(InExperienceSideSheet.Parent.Drawer).Constants

return function()
	return Constants.DRAWER_ANIM_SETTINGS.duration
end