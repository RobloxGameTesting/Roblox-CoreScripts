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

local function hydrateCatalogSortById(callback, p, callback2, p2, p3: string, dict)
	local marketplaceCatalogSortStore = DataHydration.MarketplaceCatalogSort.getMarketplaceCatalogSortStore(false)
	local marketplaceCatalogSort = marketplaceCatalogSortStore.getMarketplaceCatalogSort(p3)
	local data
	if marketplaceCatalogSort and marketplaceCatalogSort.data then
		data = marketplaceCatalogSort.data(false)
	end
	if not data or not data.content then
		return Promise.resolve()
	end

	local v = {}
	collectDedupedHydrationContent(data.content, v, {}, nil)

	local list

	if dict then
		list = {}
		for _, v2 in v do
			local entry = dict[tostring(v2.type)]
			if not entry or not entry[tostring(v2.id)] then
				table.insert(list, v2)
			end
		end
	else
		list = v
	end

	if #list == 0 then
		return Promise.resolve()
	end

	return p2.HydrateWidgetContent(p, list)
		:andThen(function(p)
			local responseBody = if p then p.responseBody else nil
			local hydratedContent = if responseBody then responseBody.hydratedContent else nil
			if hydratedContent == nil then
				return
			end

			local hydrationReduxPayload = buildHydrationReduxPayload(hydratedContent, list)
			callback(callback2(hydrationReduxPayload))
		end)
		:catch(function(err)
			Logging.warn(
				"hydrateCatalogSortById: HydrateWidgetContent failed for sort " .. p3 .. ": " .. tostring(err)
			)
		end)
end

return hydrateCatalogSortById