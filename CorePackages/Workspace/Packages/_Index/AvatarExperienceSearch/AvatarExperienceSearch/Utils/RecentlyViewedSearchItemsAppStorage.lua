local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")

local AvatarExperienceSearch = script:FindFirstAncestor("AvatarExperienceSearch")

local parent = AvatarExperienceSearch.Parent
local AXCommon = require(parent.AXCommon)
local Dash = require(parent.Dash)
local mutedError = require(parent.Loggers).mutedError

local SafeAppStorageService = AXCommon.Lib.SafeAppStorageService
local getLocalUserId = require(script.Parent.getLocalUserId)

local GetFIntAXMaxRecentlyViewedSearchItems = require(AvatarExperienceSearch.Flags.GetFIntAXMaxRecentlyViewedSearchItems)

local function getUserId() -- 2 equivalent calls inferred from this helper
	return getLocalUserId(Players) or "defaultUserId"
end

local function getItems()
	local userId = getUserId() -- inferred equivalent call
	local item = SafeAppStorageService.getItem("AXMarketplaceRecentlyViewedItems")
	if not item or item == "" then
		item = "{}"
	end

	local items = {}
	local success, result = pcall(function()
		local decoded = HttpService:JSONDecode(item)
		if decoded.userId == userId then
			items = decoded.items
		end
	end)

	if success == false then
		mutedError(`RecentlyViewedSearchItemsAppStorage getItems JSONDecode error: {result}`)
	end
	return items
end

local function removeItem(a: string, b: string) -- 2 equivalent calls inferred from this helper
	local items = getItems()
	return Dash.filter(items, function(item)
		return item.id ~= a or item.itemType ~= b
	end)
end

local function saveItems(items) -- 2 equivalent calls inferred from this helper
	local userId = getUserId() -- inferred equivalent call
	local success, result = pcall(function()
		local json = HttpService:JSONEncode({ userId = userId, items = items })
		SafeAppStorageService.setItem("AXMarketplaceRecentlyViewedItems", json)
		SafeAppStorageService.flush()
	end)

	if success == false then
		mutedError(`RecentlyViewedSearchItemsAppStorage saveItems JSONEncode error: {result}`)
	end
end

local RecentlyViewedSearchItemsAppStorage = {}

function RecentlyViewedSearchItemsAppStorage.clearItems()
	SafeAppStorageService.setItem("AXMarketplaceRecentlyViewedItems", "{}")
	SafeAppStorageService.flush()
end

function RecentlyViewedSearchItemsAppStorage.getItems()
	return getItems()
end

function RecentlyViewedSearchItemsAppStorage.removeItem(a: string, b: string)
	local items = removeItem(a, b) -- inferred equivalent call
	saveItems(items) -- inferred equivalent call
	return items
end

function RecentlyViewedSearchItemsAppStorage.addItem(id: string, itemType: string)
	local item = removeItem(id, itemType) -- inferred equivalent call
	table.insert(item, 1, { id = id, itemType = itemType })

	if #item > GetFIntAXMaxRecentlyViewedSearchItems() then
		table.remove(item)
	end
	saveItems(item) -- inferred equivalent call
	return item
end

return RecentlyViewedSearchItemsAppStorage