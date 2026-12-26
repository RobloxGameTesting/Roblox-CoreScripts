-- 2 of 2 functions are the same as in GraphQL 15.6.3 (Roblox/graphql-lua, MIT) and take their names from there

local srcWorkspace = script.Parent.Parent

local Object = require(srcWorkspace.Parent.LuauPolyfill).Object

local invariant = require(srcWorkspace.jsutils.invariant).invariant

local schemaModule = require(srcWorkspace.type.schema)

local parse = require(srcWorkspace.language.parser).parse

local executeSync = require(srcWorkspace.execution.execute).executeSync

local getIntrospectionQueryModule = require(script.Parent.getIntrospectionQuery)

local getIntrospectionQuery = getIntrospectionQueryModule.getIntrospectionQuery

local function introspectionFromSchema(schema, options)
	local optionsWithDefaults = Object.assign({
		specifiedByUrl = true,
		directiveIsRepeatable = true,
		schemaDescription = true,
		inputValueDeprecation = true,
	}, options)

	local result = executeSync({ schema = schema, document = parse(getIntrospectionQuery(optionsWithDefaults)) })
	invariant(not result.errors and result.data)

	return result.data
end

return { introspectionFromSchema = introspectionFromSchema }