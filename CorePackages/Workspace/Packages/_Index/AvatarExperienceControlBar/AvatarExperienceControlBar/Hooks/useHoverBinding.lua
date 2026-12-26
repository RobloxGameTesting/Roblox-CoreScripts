local AvatarExperienceControlBar = script:FindFirstAncestor("AvatarExperienceControlBar")

local parent = AvatarExperienceControlBar.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)

local function useHoverBinding()
	local state, setState = React.useBinding(false)

	local callback = React.useCallback(
		function(p)
			if p == Foundation.Enums.ControlState.Default then
				setState(false)
			elseif p == Foundation.Enums.ControlState.Hover then
				setState(true)
			end
		end,
		{}
	)

	return state, callback
end

return useHoverBinding