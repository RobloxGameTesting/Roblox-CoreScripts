local Constants = require(script.Constants)
local SwitchServerConfirmation = require(script.SwitchServerConfirmation)
local SwitchServerTelemetry = require(script.Telemetry.SwitchServerTelemetry)
local GetSwitchServerStore = require(script.Stores.GetSwitchServerStore)

return {
	Constants = Constants,
	SwitchServerConfirmation = SwitchServerConfirmation,
	SwitchServerTelemetry = SwitchServerTelemetry,
	GetSwitchServerStore = GetSwitchServerStore,
	["jest.config"] = script["jest.config"],
}