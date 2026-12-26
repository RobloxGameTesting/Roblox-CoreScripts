local VirtualEventsState = script:FindFirstAncestor("VirtualEventsState")

local network = require(VirtualEventsState.network)
local NetworkingGames = network.NetworkingGames
local mediaimpl = require(script.Parent["media.impl"])

return mediaimpl(NetworkingGames)