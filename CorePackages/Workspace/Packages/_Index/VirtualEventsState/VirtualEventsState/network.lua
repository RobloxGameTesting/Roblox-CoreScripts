local VirtualEventsState = script:FindFirstAncestor("VirtualEventsState")

local HttpRequest = require(VirtualEventsState.Parent.HttpRequest)
local RoduxNetworking = require(VirtualEventsState.Parent.RoduxNetworking)
local NetworkingVirtualEvents = require(VirtualEventsState.Parent.NetworkingVirtualEvents)
local NetworkingGames = require(VirtualEventsState.Parent.NetworkingGames)
local logger = require(VirtualEventsState.logger)

local maxRetryCount = game:DefineFastInt("VirtualEventsHttpRetryCount", 3)

local networkImpl = HttpRequest.config({
	requestFunction = function(p, p2, p3)
		logger:debug("GET {}", p)

		return HttpRequest.requestFunctions.RequestInternal(p, p2, p3)
	end,

	postRequestFunction = function(p, p2)
		logger:debug("{} {} {}", p.StatusCode, p2.url, p.Body)
	end,

	maxRetryCount = maxRetryCount,
})

local roduxNetworking = RoduxNetworking.config({
	keyPath = "VirtualEvents.networkStatus",
	networkImpl = networkImpl,
})

local networkingVirtualEvents = NetworkingVirtualEvents.config({ roduxNetworking = roduxNetworking })

local networkingGames = NetworkingGames.config({ roduxNetworking = roduxNetworking })

return {
	RoduxNetworking = roduxNetworking,
	NetworkingVirtualEvents = networkingVirtualEvents,
	NetworkingGames = networkingGames,
}