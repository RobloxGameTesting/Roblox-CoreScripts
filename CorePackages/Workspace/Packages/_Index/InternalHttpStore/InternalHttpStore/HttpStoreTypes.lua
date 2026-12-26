local parent = script.Parent
local parent2 = parent.Parent

local Signals = require(parent2.Signals)
local HttpSignals = require(parent2.HttpSignals)

local httpResponseStatus = table.freeze({
	NotStarted = "NotStarted",
	Fetching = "Fetching",
	Success = "Success",
	Failed = "Failed",
})

return { HttpResponseStatus = httpResponseStatus }