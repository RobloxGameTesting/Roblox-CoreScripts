local AvatarExperienceCommon = script:FindFirstAncestor("AvatarExperienceCommon")
local parent = AvatarExperienceCommon.Parent

local React = require(parent.React)

local AnimatedVisibilityContext = require(script.Parent.AnimatedVisibilityContext)

local function useAnimatedVisibility()
	local animatedVisibility = React.useContext(AnimatedVisibilityContext)

	if not animatedVisibility then
		warn("useAnimatedVisibility must be used within a AnimatedVisibilityProvider")
		return nil
	end

	return animatedVisibility
end

return useAnimatedVisibility