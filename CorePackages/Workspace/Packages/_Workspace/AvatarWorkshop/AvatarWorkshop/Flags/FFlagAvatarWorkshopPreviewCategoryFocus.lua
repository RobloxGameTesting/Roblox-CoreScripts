local AvatarWorkshop = script:FindFirstAncestor("AvatarWorkshop")
local parent = AvatarWorkshop.Parent

local SharedFlags = require(parent.SharedFlags)

return game:DefineFastFlag("AvatarWorkshopPreviewCategoryFocus", false)
	and SharedFlags.FFlagAvatarWorkshopReplacesAvatarSwitcher