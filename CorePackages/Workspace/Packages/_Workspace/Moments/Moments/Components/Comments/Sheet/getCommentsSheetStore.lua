local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local Signals = require(parent.Signals)
local MomentsGetMomentsCommentsStore = require(parent.DataHydration.MomentsGetMomentsCommentsStore)

local GetCommentCollectionStore = require(Moments.Components.Comments.GetCommentCollectionStore)
local createCommentsSheetStore = require(script.Parent.createCommentsSheetStore)

local momentsGetMomentsCommentsStore = MomentsGetMomentsCommentsStore(false)
local commentCollectionStore = GetCommentCollectionStore(false)
local lastOwnerGeneration = momentsGetMomentsCommentsStore.getOwnerGeneration(false)

local state = {
	store = createCommentsSheetStore(),
	stopObservingOwner = nil,
}

state.stopObservingOwner = Signals.createEffect(function(p)
	local ownerGeneration = momentsGetMomentsCommentsStore.getOwnerGeneration(p)
	if ownerGeneration == lastOwnerGeneration then
		return
	end
	lastOwnerGeneration = ownerGeneration
	state.store.reset()
	commentCollectionStore.clear()
end)

return Signals.createComputed(function(_)
	return state.store
end)