local AvatarExperienceCommon = script:FindFirstAncestor("AvatarExperienceCommon")

local parent = AvatarExperienceCommon.Parent

local React = require(parent.React)
local Signals = require(parent.Signals)

local function useComputedSignal(a, b)
	local computed = React.useMemo(function()
		return Signals.createComputed(a, b)
	end, {})
	return computed
end

return useComputedSignal