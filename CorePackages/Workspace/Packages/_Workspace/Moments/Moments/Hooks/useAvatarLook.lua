local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)

local MomentsGetOutfitLookStore = require(parent.DataHydration.MomentsGetOutfitLookStore)
local useSignalState = SignalsReact.useSignalState
local createComputed = Signals.createComputed

local v = {
	data = createComputed(function()
		return nil
	end),
	status = createComputed(function()
		return "NotReady"
	end),
}

local function useAvatarLook(p: number?)
	local flag = p ~= nil and p > 0

	local v2 = if flag then MomentsGetOutfitLookStore(false).getAndFetchLookByOutfit(p) else v

	local signalState = useSignalState(v2.data)
	local signalState2 = useSignalState(v2.status)

	local look = if signalState ~= nil then signalState.look else nil

	local status = (not flag or signalState2 == "Failed" or signalState2 == "Ready" and look == nil) and "Unavailable"
		or look ~= nil and "Ready"
		or "Loading"

	return {
		status = status,
		look = if status == "Ready" then look else nil,
	}
end

return useAvatarLook