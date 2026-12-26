local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local MomentsComments = require(parent.DataHydration.MomentsComments)
local MomentsCreateCommentsMockNetwork = require(parent.DataHydration.MomentsCreateCommentsMockNetwork)
local MomentsStoreTypes = require(parent.DataHydration.MomentsStoreTypes)

local createCommentCollectionStore = require(script.Parent.GetCommentCollectionStore.createCommentCollectionStore)

local createCommentSessionFiltersStore = require(script.Parent.GetCommentSessionFiltersStore.createCommentSessionFiltersStore)

local function createCommentsMockHarness(p)
	local network = MomentsCreateCommentsMockNetwork({
		latencySeconds = if p ~= nil then p.latencySeconds else nil,
		postOutcome = if p ~= nil then p.postOutcome else nil,
	})
	local momentsCommentsStore = MomentsComments.createMomentsCommentsStore({ network = network })
	local commentSessionFiltersStore = createCommentSessionFiltersStore()
	local commentCollectionStore = createCommentCollectionStore({
		sessionFilters = commentSessionFiltersStore,
	})
	commentCollectionStore.selectFeed("feed-1", momentsCommentsStore.getOwnerGeneration(false))
	local done = false

	local function dispose()
		if done then
			return
		end
		done = true
		commentCollectionStore.dispose()
		momentsCommentsStore.dispose()
	end

	return {
		network = network,
		commentsEntityStore = momentsCommentsStore,
		collectionStore = commentCollectionStore,
		sessionFilters = commentSessionFiltersStore,
		dispose = dispose,
	}
end

return createCommentsMockHarness