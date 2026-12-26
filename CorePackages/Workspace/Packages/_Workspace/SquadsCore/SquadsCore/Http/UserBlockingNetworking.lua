local SquadsCore = script:FindFirstAncestor("SquadsCore")
local parent = SquadsCore.Parent

local RoduxNetworking = require(script.Parent.RoduxNetworking)

local UserBlockingNetworking = require(parent.UserBlockingNetworking)

local config = UserBlockingNetworking.config({ roduxNetworking = RoduxNetworking })

return config