local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent
local Promise = require(parent.Promise)
local Signals = require(parent.Signals)
local FFlagEnableGroupSidebarSdui = require(parent.SharedFlags).FFlagEnableGroupSidebarSdui

local createDataCache = require(DataHydration.createDataCache)
local DataHydrationTypes = require(DataHydration.DataHydrationTypes)
local GroupInfoStoreTypes = require(script.Parent.GroupInfoStoreTypes)
local createDataResolver = require(DataHydration.createDataResolver)

local function createGroupInfoStore()
	local dataCache = createDataCache()
	local dataResolver = createDataResolver({
		cache = dataCache,
		fetchFn = function(_)
			return Promise.resolve({})
		end,
	})

	local signal
	local fn
	if FFlagEnableGroupSidebarSdui then
		signal, fn = Signals.createSignal(0)
	end

	local function notifyMembershipChanged()
		fn(signal(false) + 1)
	end

	return {
		getGroupInfo = dataResolver.getCachedItem,
		getGroupInfos = dataResolver.getCachedItems,
		updateGroupInfo = dataCache.updateItem,
		updateGroupInfos = dataCache.updateItems,

		membershipChangeCount = if FFlagEnableGroupSidebarSdui then signal else nil,
		notifyMembershipChanged = if FFlagEnableGroupSidebarSdui then notifyMembershipChanged else nil,

		clear = dataResolver.clear,
		dispose = dataResolver.dispose,
	}
end

return createGroupInfoStore