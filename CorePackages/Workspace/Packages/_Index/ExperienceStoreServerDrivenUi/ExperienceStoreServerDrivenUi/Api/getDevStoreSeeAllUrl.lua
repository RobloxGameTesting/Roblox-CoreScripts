local ExperienceStoreServerDrivenUi = script:FindFirstAncestor("ExperienceStoreServerDrivenUi")
local parent = ExperienceStoreServerDrivenUi.Parent

local UrlBuilder = require(parent.UrlBuilder).UrlBuilder
local Url = require(parent.Http).Url
local SduiCapabilities = require(parent.SduiSharedUtilities).SduiCapabilities

local FFlagLuaAppDevStoreSeeAllAdvertiseOpenGameItemDetails = require(parent.SharedFlags).FFlagLuaAppDevStoreSeeAllAdvertiseOpenGameItemDetails

local urlBuilder = UrlBuilder.new({
	base = Url.APIS_URL,
	path = "experience-store/v1beta1/universes/{universeId}/dev-store-see-all",
})

local function getDevStoreSeeAllUrl(universeId: string)
	local devStoreSeeAllUrl = urlBuilder({ universeId = universeId })

	local v = {}
	local list = {
		"CAPABILITY_SUPPORTS_FOUNDATION_BADGE_OVERMEDIA_LIGHT",
		"CAPABILITY_SUPPORTS_EXPERIENCE_STORE_PURCHASE_SURFACE",
	}
	if FFlagLuaAppDevStoreSeeAllAdvertiseOpenGameItemDetails then
		table.insert(list, "CAPABILITY_SUPPORTS_OPEN_GAME_ITEM_DETAILS_ACTION")
	end
	SduiCapabilities.addToQueryParams(v, list)
	if next(v) ~= nil then
		devStoreSeeAllUrl = UrlBuilder.addQueryString(devStoreSeeAllUrl, v)
	end
	return devStoreSeeAllUrl
end

return getDevStoreSeeAllUrl