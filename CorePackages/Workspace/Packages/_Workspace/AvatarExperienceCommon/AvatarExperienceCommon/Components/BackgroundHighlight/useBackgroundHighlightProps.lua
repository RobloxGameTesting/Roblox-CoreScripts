local AvatarExperienceCommon = script:FindFirstAncestor("AvatarExperienceCommon")
local parent = AvatarExperienceCommon.Parent

local Foundation = require(parent.Foundation)

local BackgroundHighlight = require(script.Parent.BackgroundHighlight)

local useTokens = Foundation.Hooks.useTokens

return function(guiObject)
	local tokens = useTokens()

	local surface_100 = tokens.Color.Surface.Surface_100

	return {
		ZIndex = guiObject.ZIndex or 0,
		highlightColor = surface_100,
	}
end