local SquadsCore = script:FindFirstAncestor("SquadsCore")
local parent = SquadsCore.Parent

local RODUX_KEY = require(SquadsCore.Common.Constants).RODUX_KEY

local UserBlockingRodux = require(parent.UserBlockingRodux)

local config = UserBlockingRodux.config({
	keyPath = RODUX_KEY .. ".UserBlocking",
})

return config