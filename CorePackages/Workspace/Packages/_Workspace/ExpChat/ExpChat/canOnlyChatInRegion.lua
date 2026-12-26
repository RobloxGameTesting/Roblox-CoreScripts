local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent

local SharedFlags = require(parent.SharedFlags)
local FFlagAEGIS2UseGuacToShowEnabledMessage = SharedFlags.FFlagAEGIS2UseGuacToShowEnabledMessage

local UniversalAppPolicy
if FFlagAEGIS2UseGuacToShowEnabledMessage then
	UniversalAppPolicy = require(parent.UniversalAppPolicy)
end

return function()
	if not FFlagAEGIS2UseGuacToShowEnabledMessage then
		return false
	end

	return UniversalAppPolicy.getAppFeaturePolicies().getInCommsRegionBubble()
end