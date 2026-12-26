local ExperienceStoreServerDrivenUi = script:FindFirstAncestor("ExperienceStoreServerDrivenUi")
local parent = ExperienceStoreServerDrivenUi.Parent

local UrlBuilder = require(parent.UrlBuilder).UrlBuilder
local Url = require(parent.Http).Url
local GameItemType = require(ExperienceStoreServerDrivenUi.Utils.GameItemType)

local FStringDebugGameItemDetailsMockPageIdentifier = require(ExperienceStoreServerDrivenUi.Flags.FStringDebugGameItemDetailsMockPageIdentifier)

local urlBuilder = UrlBuilder.new({
	base = Url.APIS_URL,
	path = "experience-store/v1beta1/universes/{universeId}/game-item-details",
})

local urlBuilder2 = UrlBuilder.new({
	base = Url.APIS_URL,
	path = "landing-page-api/mock-api",
})

local function getGameItemDetailsUrl(data)
	if FStringDebugGameItemDetailsMockPageIdentifier ~= "" then
		return UrlBuilder.addQueryString(urlBuilder2(), {
			pageidentifier = FStringDebugGameItemDetailsMockPageIdentifier,
		})
	end
	return UrlBuilder.addQueryString(urlBuilder({ universeId = data.universeId }), {
		itemId = data.itemId,
		itemType = data.itemType,
	})
end

return getGameItemDetailsUrl