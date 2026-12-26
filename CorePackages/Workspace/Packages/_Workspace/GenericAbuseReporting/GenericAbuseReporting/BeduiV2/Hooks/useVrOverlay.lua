local GenericAbuseReporting = script:FindFirstAncestor("GenericAbuseReporting")
local parent = GenericAbuseReporting.Parent
local CoreGui = game:GetService("CoreGui")

local React = require(parent.React)
local Responsive = require(parent.Responsive)

local useIsSpatial = Responsive.useIsSpatial

local function getSyncVrOverlayOrNil(): Instance?
	local vrCentralOverlay = CoreGui:FindFirstChild("VRCentralOverlay")
	if not vrCentralOverlay then
		return nil
	end
	return vrCentralOverlay:FindFirstChildWhichIsA("SurfaceGui")
end

local function useVrOverlay()
	local isSpatial = useIsSpatial()
	local state, setState = React.useState(getSyncVrOverlayOrNil)

	React.useEffect(function()
		if not isSpatial then
			return function() end
		end

		if state then
			return function() end
		end

		local thread = task.spawn(function()
			local vrCentralOverlay = CoreGui:WaitForChild("VRCentralOverlay", 5)
			if not vrCentralOverlay then
				return
			end
			local centralOverlay_SurfaceGui = vrCentralOverlay:WaitForChild("CentralOverlay_SurfaceGui", 5)
			if centralOverlay_SurfaceGui then
				setState(centralOverlay_SurfaceGui)
			end
		end)

		return function()
			task.cancel(thread)
		end
	end, { isSpatial, state })

	if not isSpatial then
		return nil, false
	end

	return state, true
end

return useVrOverlay