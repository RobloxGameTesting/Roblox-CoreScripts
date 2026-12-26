local SquadsCore = script:FindFirstAncestor("SquadsCore")
local parent = SquadsCore.Parent

local RoduxSquads = require(parent.RoduxSquads)

local RODUX_KEY = require(SquadsCore.Common.Constants).RODUX_KEY

return RoduxSquads.config({
	keyPath = RODUX_KEY .. ".Squad",
})