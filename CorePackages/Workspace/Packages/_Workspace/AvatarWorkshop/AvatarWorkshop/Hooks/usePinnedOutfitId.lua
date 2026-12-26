local AvatarWorkshop = script:FindFirstAncestor("AvatarWorkshop")
local parent = AvatarWorkshop.Parent

local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)

local DataHydration = require(parent.DataHydration)

local PinnedOutfitGetPinnedOutfitStore = require(parent.DataHydration.PinnedOutfitGetPinnedOutfitStore)

local useSignalState = SignalsReact.useSignalState

local computed = Signals.createComputed(function()
	return nil
end)

local function usePinnedOutfitId(p: string?)
	local signalState = useSignalState(PinnedOutfitGetPinnedOutfitStore)
	local fetchPinnedOutfit = if p then signalState.getAndFetchPinnedOutfit(p) else nil
	local signalState2 = useSignalState(if fetchPinnedOutfit then fetchPinnedOutfit.data else computed)

	local signalState3 = useSignalState(if fetchPinnedOutfit then fetchPinnedOutfit.status else computed)

	return if signalState2 then signalState2.outfitId else nil, signalState3
end

return usePinnedOutfitId