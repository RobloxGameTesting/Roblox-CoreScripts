local AvatarExperienceCatalog = script:FindFirstAncestor("AvatarExperienceCatalog")
local parent = AvatarExperienceCatalog.Parent
local AvatarExperienceRodux = require(parent.AvatarExperienceRodux)
local DataHydration = require(parent.DataHydration)
local Promise = require(parent.Promise)
local Logging = require(parent.AppCommonLib).Logging
local Http = require(parent.Http)
local WidgetListInfoViewModel = require(AvatarExperienceCatalog.Components.ResultsList.WidgetListInfoViewModel)
local collectDedupedHydrationContent = require(AvatarExperienceCatalog.Sdui.Utils.collectDedupedHydrationContent)
local buildHydrationReduxPayload = require(AvatarExperienceCatalog.Sdui.Utils.buildHydrationReduxPayload)

local function getSortedEntries(p: number?)
	local marketplaceCatalogSortStore = DataHydration.MarketplaceCatalogSort.getMarketplaceCatalogSortStore(false)

	local getLastReceivedSorts = marketplaceCatalogSortStore.getLastReceivedSorts
	if not getLastReceivedSorts then
		return nil
	end
	local lastReceivedSorts = getLastReceivedSorts(false)
	if not lastReceivedSorts or not next(lastReceivedSorts) then
		return nil
	end

	local result = {}
	for id, lastReceivedSort in lastReceivedSorts do
		table.insert(result, { id = id, data = lastReceivedSort })
	end
	table.sort(result, function(a, b): boolean
		local hydrationPriority = a.data.hydrationPriority or 0
		local hydrationPriority2 = b.data.hydrationPriority or 0
		return hydrationPriority < hydrationPriority2
	end)

	if p then
		local list = {}
		for i = 1, math.min(#result, p) do
			table.insert(list, result[i])
		end
		result = list
	end

	return result
end

local function collectContent(sortedEntries)
	local content = {}
	local v = {}
	for _, sortedEntry in sortedEntries do
		local content2 = sortedEntry.data.content
		if content2 then
			collectDedupedHydrationContent(content2, content, v, sortedEntry.data.hydrationCount)
		end
	end
	return content
end

local function groupContentByType(content)
	local result = {}
	for _, item in content do
		local kind = tostring(item.type)
		if not result[kind] then
			result[kind] = {}
		end
		table.insert(result[kind], item)
	end
	return result
end

local function hydrateCatalogSortEntities(callback, p, callback2, p2, p3: number?)
	local sortedEntries = getSortedEntries(p3)
	if not sortedEntries then
		return Promise.resolve()
	end

	local content = collectContent(sortedEntries)
	if #content == 0 then
		return Promise.resolve()
	end

	local list = {}
	for _, v in groupContentByType(content) do
		local result = p2.HydrateWidgetContent(p, v)
			:andThen(function(p)
				local responseBody = if p then p.responseBody else nil
				local hydratedContent = if responseBody then responseBody.hydratedContent else nil
				if hydratedContent == nil then
					return
				end

				local hydrationReduxPayload = buildHydrationReduxPayload(hydratedContent, v)
				callback(callback2(hydrationReduxPayload))
			end)
			:catch(function(err)
				Logging.warn("hydrateCatalogSortEntities: HydrateWidgetContent failed: " .. tostring(err))
			end)
		table.insert(list, result)
	end

	return Promise.allSettled(list)
end

return hydrateCatalogSortEntities