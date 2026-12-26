local Package = script.Parent.Parent
local LuauPolyfill = require(Package.LuauPolyfill)

local Boolean = LuauPolyfill.Boolean

local IsDocumentNode = {}
local GraphQL = require(Package.GraphQL)

local Kind = GraphQL.Kind
function IsDocumentNode.isDocumentNode(node)
	return Boolean.toJSBoolean(node)
		and typeof(node) == "table"
		and Boolean.toJSBoolean(node.kind)
		and node.kind == Kind.DOCUMENT
end

return IsDocumentNode