local AvatarExperienceFlags = script:FindFirstAncestor("AvatarExperienceFlags")
local parent = AvatarExperienceFlags.Parent
local FFlagEnableMeTabProfile = require(parent.SharedFlags).FFlagEnableMeTabProfile
local defineFastFlag = game:DefineFastFlag("AXEnableFoundationSegmentedMenu", false)
return defineFastFlag or FFlagEnableMeTabProfile