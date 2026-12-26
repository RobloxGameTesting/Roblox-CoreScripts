local AvatarExperienceCommon = script:FindFirstAncestor("AvatarExperienceCommon")
local parent = AvatarExperienceCommon.Parent
local React = require(parent.React)

local AvatarExperienceUIKit = require(parent.AvatarExperienceUIKit)
local AXTooltip = AvatarExperienceUIKit.AXTooltipComponents.AXTooltip

local useAXTooltipViewModel = require(script.Parent.useAXTooltipViewModel)

local function AXTooltipContainer(p)
	local axTooltipViewModel = useAXTooltipViewModel(p)
	return React.createElement(AXTooltip, axTooltipViewModel)
end

return AXTooltipContainer