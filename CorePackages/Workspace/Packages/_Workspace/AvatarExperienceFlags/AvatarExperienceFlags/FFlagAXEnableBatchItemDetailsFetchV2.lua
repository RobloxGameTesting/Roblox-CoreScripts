local AvatarExperienceFlags = script:FindFirstAncestor("AvatarExperienceFlags")
local parent = AvatarExperienceFlags.Parent
local FFlagEnableInspectAndBuyV2RootFlag = require(parent.SharedFlags).FFlagEnableInspectAndBuyV2RootFlag

return FFlagEnableInspectAndBuyV2RootFlag and game:DefineFastFlag("AXEnableBatchItemDetailsFetchV2", false)