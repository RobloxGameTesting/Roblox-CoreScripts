local AvatarExperienceCommon = script:FindFirstAncestor("AvatarExperienceCommon")
local parent = AvatarExperienceCommon.Parent

local Responsive = require(parent.Responsive)

local function useIsDirectional(): boolean
	local lastInput = Responsive.useLastInput()
	local preferredInput = Responsive.usePreferredInput()
	return preferredInput == Responsive.Input.Directional or lastInput == Responsive.Input.Directional
end

return useIsDirectional