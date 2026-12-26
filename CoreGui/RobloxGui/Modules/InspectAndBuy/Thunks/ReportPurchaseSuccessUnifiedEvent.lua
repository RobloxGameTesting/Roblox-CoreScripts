local Package = script.Parent.Parent
local Thunk = require(Package.Thunk)
local Analytics = require(Package.Services.Analytics)
local GetPurchaseAnalyticsOptions = require(Package.Selectors.GetPurchaseAnalyticsOptions)

local list = { Analytics }

local function ReportPurchaseSuccessUnifiedEvent(player, p, p2: number?)
	return Thunk.new(script.Name, list, function(object, analytics)
		local analytics2 = analytics[Analytics]

		analytics2.reportPurchaseSuccessUnifiedEvent(
			p,
			player,
			GetPurchaseAnalyticsOptions(object:getState(), player, p, p2)
		)
	end)
end

return ReportPurchaseSuccessUnifiedEvent