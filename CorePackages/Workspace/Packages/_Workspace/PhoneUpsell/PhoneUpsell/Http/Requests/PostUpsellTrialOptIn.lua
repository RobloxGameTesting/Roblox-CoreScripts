local HttpService = game:GetService("HttpService")
local PhoneUpsell = script:FindFirstAncestor("PhoneUpsell")
local parent = PhoneUpsell.Parent
local Url = require(parent.Http).Url

return function(callback, upsellCardType: string)
	local text = string.format("%supsellcard/trial-opt-in", Url.APIS_URL)
	local postBody = HttpService:JSONEncode({ upsellCardType = upsellCardType })
	return callback(text, "POST", { postBody = postBody })
end