local CurrencyTransfers = script:FindFirstAncestor("CurrencyTransfers")
local parent = CurrencyTransfers.Parent

local ContentProvider = game:GetService("ContentProvider")

local HttpRequest = require(CurrencyTransfers.NetworkRequests.HttpRequest)

local function getEconomyUserCurrencyUrl()
	local text = string.gsub(ContentProvider.BaseUrl:lower(), "/m.", "/www.")
	text = string.gsub(text, "http:", "https:")
	local text2 = string.gsub(text, "https://www.", "https://economy.")
	return text2 .. "v1/user/currency"
end

local function getBalanceRequest(p, p2)
	local httpRequest = if p2 ~= nil then HttpRequest.fromNetworkImpl(p2) else HttpRequest.new(p)
	local economyUserCurrencyUrl = getEconomyUserCurrencyUrl()
	return httpRequest:get(economyUserCurrencyUrl):andThen(function(p)
		local robux = if p.robux ~= nil then p.robux else p.Robux
		return robux or 0
	end)
end

return getBalanceRequest