-- 2 of 2 functions are the same as in GraphQL 15.6.3 (Roblox/graphql-lua, MIT) and take their names from there

local srcWorkspace = script.Parent.Parent
local rootWorkspace = srcWorkspace.Parent
local LuauPolyfill = require(rootWorkspace.LuauPolyfill)

local astModule = require(srcWorkspace.language.ast)

local executeModule = require(srcWorkspace.execution.execute)

local schemaModule = require(srcWorkspace.type.schema)

local definitionModule = require(srcWorkspace.type.definition)

local function subscribe(_)
	error("graphql-lua does not currently implement subscriptions")
end

local function createSourceEventStream(
	schema,
	document,
	rootValue,
	contextValue,
	variableValues,
	operationName: string?,
	fieldResolver
)
	error("graphql-lua does not currently implement subscriptions")
end

return {
	subscribe = subscribe,
	createSourceEventStream = createSourceEventStream,
}