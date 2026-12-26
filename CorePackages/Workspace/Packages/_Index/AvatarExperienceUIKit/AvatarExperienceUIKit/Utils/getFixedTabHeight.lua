local AvatarExperienceUIKit = script:FindFirstAncestor("AvatarExperienceUIKit")
local parent = AvatarExperienceUIKit.Parent
local Foundation = require(parent.Foundation)

local AvatarExperienceFlags = require(parent.AvatarExperienceFlags)
local FFlagAXCategoryTabFullRowTapArea = AvatarExperienceFlags.FFlagAXCategoryTabFullRowTapArea

local function getFixedTabHeight(p)
	return if FFlagAXCategoryTabFullRowTapArea then p.Size.Size_1000 else p.Size.Size_800
end

return getFixedTabHeight