local ChatUIPrimitives = script:FindFirstAncestor("ChatUIPrimitives")
local parent = ChatUIPrimitives.Parent
local Signals = require(parent.Signals)
local Types = require(ChatUIPrimitives.UniversalMessage.Types)
local createExpressionCatalogResource = require(ChatUIPrimitives.createExpressionCatalogResource)

local function noop() end

local function create(callback)
	return createExpressionCatalogResource(callback)
end

local function createStatic(p)
	local computed = Signals.createComputed(function(_)
		return p
	end)
	return {
		getCatalog = computed,
		acquire = noop,
		release = noop,
	}
end

return {
	create = create,
	createStatic = createStatic,
}