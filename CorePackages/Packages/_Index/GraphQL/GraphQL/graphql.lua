-- 2 of 3 functions are the same as in GraphQL 15.6.3 (Roblox/graphql-lua, MIT) and take their names from there; others: the main chunk

local parent = script.Parent

local parent2 = parent.Parent
local LuauPolyfill = require(parent2.LuauPolyfill)
local Error = LuauPolyfill.Error
local Promise = require(parent2.Promise)

local PromiseOrValue = require(parent.jsutils.PromiseOrValue)

local isPromise = require(parent.jsutils.isPromise).isPromise

local source2 = require(parent.language.source)

local parse = require(parent.language.parser).parse

local definition = require(parent.type.definition)

local schema2 = require(parent.type.schema)

local validate = require(parent.validation.validate).validate

local validateSchema = require(parent.type.validate).validateSchema

local executionExecute = require(parent.execution.execute)
local execute = executionExecute.execute

local Graphql = {}

local graphqlImpl

function Graphql.graphql(args)
	return Promise.new(function(resolve)
		return resolve(graphqlImpl(args))
	end)
end

function Graphql.graphqlSync(args)
	local result = graphqlImpl(args)

	if isPromise(result) then
		error(Error.new("GraphQL execution failed to complete synchronously."))
	end

	return result
end

function graphqlImpl(args)
	local schema = args.schema
	local source = args.source
	local rootValue = args.rootValue
	local contextValue = args.contextValue
	local variableValues = args.variableValues
	local operationName = args.operationName
	local fieldResolver = args.fieldResolver
	local typeResolver = args.typeResolver

	local schemaValidationErrors = validateSchema(schema)
	if #schemaValidationErrors > 0 then
		return { errors = schemaValidationErrors }
	end

	local document
	local ok, syntaxError = pcall(function()
		document = parse(source)
	end)
	if not ok then
		return { errors = { syntaxError } }
	end

	local validationErrors = validate(schema, document)
	if #validationErrors > 0 then
		return { errors = validationErrors }
	end

	return execute({
		schema = schema,
		document = document,
		rootValue = rootValue,
		contextValue = contextValue,
		variableValues = variableValues,
		operationName = operationName,
		fieldResolver = fieldResolver,
		typeResolver = typeResolver,
	})
end

return Graphql