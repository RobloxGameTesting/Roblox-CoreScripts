local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local SharedFlags = require(parent.SharedFlags)
local SignalsReact = require(parent.SignalsReact)

local FFlagEnableArgus = SharedFlags.FFlagEnableArgus

local GetMomentsCapabilities = require(parent.MomentsCommon.GetMomentsCapabilities)

local function useIsMomentsViewingEligible()
	local signalState = SignalsReact.useSignalState(GetMomentsCapabilities(false).getHasMomentsAccess)

	return FFlagEnableArgus and signalState
end

return useIsMomentsViewingEligible