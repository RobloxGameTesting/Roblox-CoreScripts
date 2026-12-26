local AvatarExperienceCommon = script:FindFirstAncestor("AvatarExperienceCommon")
local parent = AvatarExperienceCommon.Parent

local React = require(parent.React)

local createAnimatedVisibilityStore = require(script.Parent.createAnimatedVisibilityStore)
local AnimatedVisibilityContext = require(script.Parent.AnimatedVisibilityContext)

local function AnimatedVisibilityProvider(props)
	local animatedVisibilityStore = React.useMemo(function()
		return createAnimatedVisibilityStore(props.initialRatio)
	end, {})

	React.useEffect(function()
		return function()
			animatedVisibilityStore.destroy()
		end
	end, { animatedVisibilityStore })

	return React.createElement(AnimatedVisibilityContext.Provider, {
		value = { animatedMenusStore = animatedVisibilityStore },
	}, props.children)
end

return AnimatedVisibilityProvider