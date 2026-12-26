local SquadsCore = script:FindFirstAncestor("SquadsCore")
local parent = SquadsCore.Parent

local RoduxNetworking = require(script.Parent.RoduxNetworking)

return require(parent.NetworkingSquads).config({ roduxNetworking = RoduxNetworking })