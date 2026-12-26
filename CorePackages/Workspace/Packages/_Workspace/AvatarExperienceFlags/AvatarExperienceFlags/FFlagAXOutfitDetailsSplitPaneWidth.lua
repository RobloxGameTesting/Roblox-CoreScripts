local AvatarExperienceFlags = script:FindFirstAncestor("AvatarExperienceFlags")
local parent = AvatarExperienceFlags.Parent
local FFlagEnableSplitPane = require(parent.SharedFlags).FFlagEnableSplitPane

return game:DefineFastFlag("AXOutfitDetailsSplitPaneWidth", false) and FFlagEnableSplitPane