local createExpressionCooldownStore = require(script.Parent.createExpressionCooldownStore)
local expressionCooldownStore = require(script.Parent.expressionCooldownStore)

local dict = {}

local function getExpressionCooldownStore(key: string?)
	if key == nil then
		return expressionCooldownStore
	end
	local v = dict[key]
	if v == nil then
		v = createExpressionCooldownStore()
		dict[key] = v
	end
	return v
end

local function _resetForTesting()
	expressionCooldownStore._resetForTesting()
	table.clear(dict)
end

return {
	getExpressionCooldownStore = getExpressionCooldownStore,
	_resetForTesting = _resetForTesting,
}