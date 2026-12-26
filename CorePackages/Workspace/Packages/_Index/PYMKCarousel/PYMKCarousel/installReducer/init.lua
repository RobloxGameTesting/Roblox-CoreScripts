local PYMKCarousel = script:FindFirstAncestor("PYMKCarousel")
local dependencies = require(PYMKCarousel.dependencies)

local Rodux = dependencies.Rodux
local RoduxNetworking = dependencies.RoduxNetworking
local RoduxAnalytics = require(script.RoduxAnalytics)
local Users = require(script.Users)
local Friends = require(script.Friends)

local OmniTypes = require(PYMKCarousel.Common.OmniTypes)

return function(p)
	if p.contentType and p.treatmentType then
		return (Rodux.combineReducers({
			Users = Users(p),
			Friends = Friends(p),
			NetworkStatus = RoduxNetworking.installReducer(),
			Analytics = RoduxAnalytics(p),
		}))
	end
	return nil
end