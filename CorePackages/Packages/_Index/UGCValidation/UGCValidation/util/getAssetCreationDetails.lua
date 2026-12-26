local parent = script.Parent.Parent

local APIUtil = require(parent.util.APIUtil)

local HttpService = game:GetService("HttpService")

local baseDomain = APIUtil.getBaseDomain()
local text = string.format("https://itemconfiguration.%s", baseDomain)
local text2 = text .. "v1/creations/get-asset-details"

local function getAssetCreationDetails(assetIds)
	local success, json = APIUtil.requestAndRetryPost(text2, HttpService:JSONEncode({ assetIds = assetIds }))

	if success then
		return true, HttpService:JSONDecode(json)
	end
	return false, json
end

return getAssetCreationDetails