local Package = script.Parent.Parent
local LuauPolyfill = require(Package.LuauPolyfill)
local Boolean = LuauPolyfill.Boolean
local Object = LuauPolyfill.Object
local FixSchemaAst = {}
local GraphQL = require(Package.GraphQL)

local buildASTSchema = GraphQL.buildASTSchema

local types = require(script.Parent.types)

local getDocumentNodeFromSchema = require(script.Parent["print-schema-with-directives"]).getDocumentNodeFromSchema

local function buildFixedSchema(state, p)
	local documentNode = getDocumentNodeFromSchema(state)
	return buildASTSchema(documentNode, Object.assign({}, Boolean.toJSBoolean(p) and p or {}))
end
function FixSchemaAst.fixSchemaAst(self, p)
	local fixedSchema
	if not Boolean.toJSBoolean(self.astNode) or not Boolean.toJSBoolean(self.extensionASTNodes) then
		fixedSchema = buildFixedSchema(self, p)
	end

	if not Boolean.toJSBoolean(self.astNode) and fixedSchema and Boolean.toJSBoolean(fixedSchema.astNode) then
		self.astNode = fixedSchema.astNode
	end

	if not Boolean.toJSBoolean(self.extensionASTNodes) and fixedSchema and Boolean.toJSBoolean(fixedSchema.astNode) then
		self.extensionASTNodes = fixedSchema.extensionASTNodes
	end

	return self
end

return FixSchemaAst