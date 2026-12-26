local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent
local Signals = require(parent.Signals)

local createInspectAvatarTooltipStore = require(script.createInspectAvatarTooltipStore)

return Signals.createComputed(createInspectAvatarTooltipStore)