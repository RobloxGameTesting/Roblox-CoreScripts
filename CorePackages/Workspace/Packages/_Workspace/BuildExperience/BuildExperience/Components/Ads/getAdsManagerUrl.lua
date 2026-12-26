local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local UrlBuilder = require(parent.UrlBuilder).UrlBuilder

local urlBuilder = UrlBuilder.fromString("create:advertise")
local urlBuilder2 = UrlBuilder.fromString("create:advertise/manage")

local function getDefaultAdsManagerUrl()
	return urlBuilder()
end

local function getAdsManagerUrl(universeId: number?)
	if universeId == nil or universeId <= 0 then
		return getDefaultAdsManagerUrl()
	end

	return UrlBuilder.addQueryString(urlBuilder2(), { universeId = universeId })
end

return {
	getDefaultAdsManagerUrl = getDefaultAdsManagerUrl,
	getAdsManagerUrl = getAdsManagerUrl,
}