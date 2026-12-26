local parent = script.Parent

local BuyRobuxRouting = require(parent.BuyRobuxRouting)

local function openBuyRobux(p, callback, p2: string)
	BuyRobuxRouting.logBuyRobuxRoutingCallsite(p2)
	local resolved = BuyRobuxRouting.resolveAndLogDestination(p)
	if resolved.kind == "web" then
		callback(resolved.url)
		return
	end

	callback(BuyRobuxRouting.fallbackWebUrl(p))
end

return {
	openBuyRobux = openBuyRobux,
	["jest.config"] = script["jest.config"],
}