local parent = script.Parent.Parent

local APIUtil = require(parent.util.APIUtil)

local HttpService = game:GetService("HttpService")

local baseDomain = APIUtil.getBaseDomain()
local text = string.format("https://apis.%s", baseDomain)
local formatString = text .. "assets/rcc/v1/assets/%s"

local function getAssetCreationDetailsRCC(p: string)
	local text = string.format(formatString, p)
	local success, json = APIUtil.requestAndRetryGet(text)

	if success then
		return true, HttpService:JSONDecode(json)
	end
	return false, json
end

return getAssetCreationDetailsRCC