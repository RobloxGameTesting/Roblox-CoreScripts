local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local React = require(parent.React)
local Signals = require(parent.Signals)

local GetNextToastCoordinator = require(Moments.Engagement.GetNextToastCoordinator)

local function useEngagementToastSurface(flag: boolean, flag2: boolean)
	local result = React.useMemo(function()
		local signal, set = Signals.createSignal(false)
		return { get = signal, set = set }
	end, {})

	React.useEffect(function()
		result.set(flag2)
	end, { result, flag2 })

	React.useEffect(function()
		if not flag then
			return nil
		end
		return GetNextToastCoordinator(false).markSurfaceVisible(result.get)
	end, { result, flag })
end

return useEngagementToastSurface