local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent
local FFlagEnableSplitPane = require(parent.SharedFlags).FFlagEnableSplitPane

return game:DefineFastFlag("ProfileBlockingModalAboveSplitPane", false) and FFlagEnableSplitPane