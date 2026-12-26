local OneByTwoTileTelemetry = require(script.OneByTwoTileTelemetry)
local TwoByOneTileTelemetry = require(script.TwoByOneTileTelemetry)
local Events = require(script.Events)

return {
	OneByTwoTileTelemetry = OneByTwoTileTelemetry,
	TwoByOneTileTelemetry = TwoByOneTileTelemetry,
	Events = Events,
	["jest.config"] = script["jest.config"],
}