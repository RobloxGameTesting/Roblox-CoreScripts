local AvatarExperienceCatalog = script:FindFirstAncestor("AvatarExperienceCatalog")
local HttpService = game:GetService("HttpService")

local parent = AvatarExperienceCatalog.Parent
local Http = require(parent.Http)
local Url = Http.Url

local function trackSponsoredItemClick(callback, encryptedAdTrackingData: string)
	local text = string.format("%sv2/tracking/click", Url.AD_CONFIGURATION_URL)

	local postBody = HttpService:JSONEncode({
		encryptedAdTrackingData = encryptedAdTrackingData,
		campaignTargetType = "Asset",
		placementLocation = "AvatarShop",
	})

	return callback(text, "POST", { postBody = postBody })
end

return trackSponsoredItemClick