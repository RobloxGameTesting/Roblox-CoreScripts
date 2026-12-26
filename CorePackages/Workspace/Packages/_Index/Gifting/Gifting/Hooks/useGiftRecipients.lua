local Gifting = script:FindFirstAncestor("Gifting")
local parent = Gifting.Parent

local DataHydration = require(parent.DataHydration)
local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)

local createCanGiftStore = require(Gifting.Stores.createCanGiftStore)
local FindRecipientsResponseModel = require(Gifting.Models.FindRecipientsResponseModel)
local getCanGiftStore = require(Gifting.Stores.getCanGiftStore)
local itemGiftabilityCacheKey = require(Gifting.Stores.itemGiftabilityCacheKey)
local Types = require(Gifting.Types)

local DataStatus = DataHydration.DataStatus
local buildItemGiftabilityKey = itemGiftabilityCacheKey.buildItemGiftabilityKey

local v = {}

local v2 = {
	recipients = {},
	isLoading = false,
	isLoadingMore = false,
	hasFailed = false,
	nextCursor = nil,
}

local function buildItemsSignature(current): string?
	if current == nil or #current == 0 then
		return nil
	end

	local itemGiftabilityKeys = {}
	for _, item in current do
		table.insert(itemGiftabilityKeys, buildItemGiftabilityKey(item))
	end
	return table.concat(itemGiftabilityKeys, ",")
end

local function requestPages(canGiftStore, items, searchTerm: string, items2, pages)
	local pages2 = {}
	local function requestPage(cursor: string?)
		local page = pages[#pages2 + 1]
		if page ~= nil and page.query.cursor == cursor then
			table.insert(pages2, page)
			return
		end
		local query = { items = items, searchTerm = searchTerm, cursor = cursor }
		table.insert(pages2, { query = query, result = canGiftStore.getAndFetchRecipients(query) })
	end

	requestPage(nil)
	for _, item in items2 do
		requestPage(item)
	end
	return pages2
end

local function createPagesSignal(list)
	return Signals.createComputed(function(p)
		local recipients = {}
		local isLoading = false
		local isLoadingMore = false
		local hasFailed = false
		local nextCursor

		for k, item in list do
			local status = item.result.status(p)
			local data = item.result.data(p)

			if status == DataStatus.NotReady then
				if k == 1 then
					isLoading = true
				else
					isLoadingMore = true
				end
			elseif status == DataStatus.Failed then
				hasFailed = true
			end

			if data ~= nil and status ~= DataStatus.Failed then
				for _, recipient in data.recipients do
					table.insert(recipients, recipient)
				end
			end

			if k == #list then
				nextCursor = if status == DataStatus.Ready and data ~= nil then data.nextCursor else nil
			end
		end

		return {
			recipients = recipients,
			isLoading = isLoading,
			isLoadingMore = isLoadingMore,
			hasFailed = hasFailed,
			nextCursor = nextCursor,
		}
	end)
end

local computed = Signals.createComputed(function()
	return v2
end)

local function useGiftRecipients(current, value: string?)
	local canGiftStore = getCanGiftStore(false)

	local searchTerm = value or ""
	local state, setState = React.useState(nil)

	local itemsSignature = buildItemsSignature(current)
	local searchKey = ("%*\0%*"):format(itemsSignature or "", searchTerm)
	local items = if state ~= nil and state.searchKey == searchKey then state.cursors else v

	local ref = React.useRef(current)
	ref.current = current

	local ref2 = React.useRef(nil)
	local list = React.useMemo(function()
		local current = ref.current
		if current == nil or itemsSignature == nil then
			return {}
		end
		local refCurrent = ref2.current
		local pages = if refCurrent ~= nil and refCurrent.searchKey == searchKey then refCurrent.pages else {}
		local pages2 = requestPages(canGiftStore, current, searchTerm, items, pages)
		ref2.current = { searchKey = searchKey, pages = pages2 }
		return pages2
	end, { canGiftStore, itemsSignature, searchTerm, items })

	local result = React.useMemo(function()
		if #list == 0 then
			return computed
		end
		return createPagesSignal(list)
	end, { list })

	local signalState = SignalsReact.useSignalState(result)

	local nextCursor = signalState.nextCursor
	local loadMore = React.useCallback(function()
		if nextCursor == nil then
			return
		end
		local clone = table.clone(items)
		table.insert(clone, nextCursor)
		setState({ searchKey = searchKey, cursors = clone })
	end, { nextCursor, items, searchKey })

	local retry = React.useCallback(function()
		for _, item in list do
			if item.result.status(false) == DataStatus.Failed then
				canGiftStore.getAndFetchRecipients(item.query)
			end
		end
	end, { canGiftStore, list })

	return {
		recipients = signalState.recipients,
		isLoading = signalState.isLoading,
		isLoadingMore = signalState.isLoadingMore,
		hasFailed = signalState.hasFailed,
		hasMore = nextCursor ~= nil,
		loadMore = loadMore,
		retry = retry,
	}
end

return useGiftRecipients