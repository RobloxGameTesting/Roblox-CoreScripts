local AvatarExperienceCommon = script:FindFirstAncestor("AvatarExperienceCommon")
local parent = AvatarExperienceCommon.Parent
local Signals = require(parent.Signals)

local createAXTooltipStore = require(script.createAXTooltipStore)

return Signals.createComputed(createAXTooltipStore)