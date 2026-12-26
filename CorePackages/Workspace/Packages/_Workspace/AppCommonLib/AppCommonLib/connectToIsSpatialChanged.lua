local AppCommonLib = script:FindFirstAncestor("AppCommonLib")
local parent = AppCommonLib.Parent

local VRService = require(parent.MockableProxyServices).VRService

local isSpatial = require(script.Parent.isSpatial)

local function connectToIsSpatialChanged(callback, flag: boolean?)
	local lastSpatial = isSpatial()

	local vREnabledChangedConnection = VRService:GetPropertyChangedSignal("VREnabled"):Connect(function()
		local spatial = isSpatial()
		if spatial == lastSpatial then
			return
		end
		lastSpatial = spatial
		callback(spatial)
	end)

	if flag then
		callback(lastSpatial)
	end

	return vREnabledChangedConnection
end

return connectToIsSpatialChanged