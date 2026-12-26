local AvatarExperienceCommon = script:FindFirstAncestor("AvatarExperienceCommon")
local parent = AvatarExperienceCommon.Parent

local React = require(parent.React)

local BackgroundHighlight = require(script.Parent.BackgroundHighlight)
local useBackgroundHighlightProps = require(script.Parent.useBackgroundHighlightProps)

local function BackgroundHighlightContainer(p)
	local backgroundHighlightProps = useBackgroundHighlightProps(p)
	return React.createElement(BackgroundHighlight, backgroundHighlightProps)
end

return BackgroundHighlightContainer