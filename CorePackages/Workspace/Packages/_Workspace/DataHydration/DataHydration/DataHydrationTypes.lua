local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent
local Signals = require(parent.Signals)

return {
	DataStatus = { NotReady = "NotReady", Ready = "Ready", Failed = "Failed" },
}