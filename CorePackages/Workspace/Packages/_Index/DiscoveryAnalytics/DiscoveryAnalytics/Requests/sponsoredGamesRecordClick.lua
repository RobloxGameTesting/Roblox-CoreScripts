local DiscoveryAnalytics = script:FindFirstAncestor("DiscoveryAnalytics")
local parent = DiscoveryAnalytics.Parent

local Url = require(parent.Http).Url

return function(callback, p: string)
	local text = string.format("%sv1/sponsored-games/click", Url.ADS_URL)

	return callback(text, "POST", { postBody = '"' .. p .. '"' })
end