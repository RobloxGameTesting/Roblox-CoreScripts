local VirtualEventsState = script:FindFirstAncestor("VirtualEventsState")

local network = require(VirtualEventsState.network)
local NetworkingGames = network.NetworkingGames
local experienceDetailsimpl = require(script.Parent["experienceDetails.impl"])

return experienceDetailsimpl(NetworkingGames)