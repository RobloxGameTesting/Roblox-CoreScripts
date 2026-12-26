local createAppAttentionStore = require(script.createAppAttentionStore)
local observeAway = require(script.observeAway)

return {
	createAppAttentionStore = createAppAttentionStore,
	observeAway = observeAway,
	["jest.config"] = script["jest.config"],
}