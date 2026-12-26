local ActionHandlers = require(script.ActionHandlers)
local SignalsMiddleware = require(script.SignalsMiddleware)

return {
	createSignalsMiddleware = SignalsMiddleware,
	ActionHandlers = ActionHandlers,
	["jest.config"] = script["jest.config"],
}