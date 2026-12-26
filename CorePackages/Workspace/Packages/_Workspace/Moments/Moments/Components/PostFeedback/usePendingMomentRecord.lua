local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local SignalsReact = require(parent.SignalsReact)
local MomentsStoreTypes = require(parent.DataHydration.MomentsStoreTypes)
local MomentsGetMomentsUserStore = require(parent.DataHydration.MomentsGetMomentsUserStore)

local function usePendingMomentRecord(momentId: string)
	local signalState = SignalsReact.useSignalState(MomentsGetMomentsUserStore(false).getPendingUserMoments)
	for _, state in signalState do
		if state == nil then
			continue
		end
		for _, state2 in state do
			if state2.moment.momentId == momentId then
				return if state2.publishedMoment == nil then state2 else nil
			end
		end
	end
	return nil
end

return usePendingMomentRecord