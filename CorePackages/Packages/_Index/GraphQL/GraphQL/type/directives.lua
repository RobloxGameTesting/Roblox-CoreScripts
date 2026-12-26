-- 5 of 6 functions are the same as in GraphQL 15.6.3 (Roblox/graphql-lua, MIT) and take their names from there; others: the main chunk

local parent = script.Parent.Parent
local parent2 = parent.Parent

local LuauPolyfill = require(parent2.LuauPolyfill)
local Array = LuauPolyfill.Array
local Error = LuauPolyfill.Error
local Map = LuauPolyfill.Map
local Object = LuauPolyfill.Object
local coerceToMap = LuauPolyfill.coerceToMap

local ObjMap = require(parent.jsutils.ObjMap)

local ObjMap2 = require(script.Parent.Parent.jsutils.ObjMap)

local inspect = require(script.Parent.Parent.jsutils.inspect).inspect
local toObjMap = require(script.Parent.Parent.jsutils.toObjMap).toObjMap
local devAssert = require(script.Parent.Parent.jsutils.devAssert).devAssert
local instanceOf = require(script.Parent.Parent.jsutils.instanceOf)
local isObjectLike = require(script.Parent.Parent.jsutils.isObjectLike).isObjectLike

local ast = require(script.Parent.Parent.language.ast)

local directiveLocation = require(script.Parent.Parent.language.directiveLocation)

local DirectiveLocation = directiveLocation.DirectiveLocation

local definition = require(script.Parent.definition)

local scalars = require(script.Parent.scalars)
local GraphQLString = scalars.GraphQLString
local GraphQLBoolean = scalars.GraphQLBoolean
local argsToArgsConfig = definition.argsToArgsConfig
local GraphQLNonNull = definition.GraphQLNonNull

local GraphQLDirective

function isDirective(directive)
	return instanceOf(directive, GraphQLDirective)
end

function assertDirective(directive)
	if not isDirective(directive) then
		error(Error.new(("Expected %s to be a GraphQL directive."):format(inspect(directive))))
	end

	return directive
end

GraphQLDirective = {}
GraphQLDirective.__index = GraphQLDirective

function GraphQLDirective.new(config)
	local self = {}

	self.name = config.name
	self.description = config.description
	self.locations = config.locations
	self.isRepeatable = if config.isRepeatable then true else false
	self.extensions = config.extensions and toObjMap(config.extensions)
	self.astNode = config.astNode

	devAssert(config.name, "Directive must be named.")
	devAssert(
		Array.isArray(config.locations),
		("@%s locations must be an Array."):format(config.name)
	)

	local args = if config.args then config.args else {}

	devAssert(
		isObjectLike(args) and not (Array.isArray(args) and next(args) ~= nil) or instanceOf(args, Map),
		("@%s args must be an object with argument names as keys."):format(config.name)
	)

	self.args = Array.map(coerceToMap(args):entries(), function(entries)
		local argName, argConfig = entries[1], entries[2]

		return {
			name = argName,
			description = argConfig.description,
			type = argConfig.type,
			defaultValue = argConfig.defaultValue,
			deprecationReason = argConfig.deprecationReason,
			extensions = argConfig.extensions and toObjMap(argConfig.extensions),
			astNode = argConfig.astNode,
		}
	end)

	return setmetatable(self, GraphQLDirective)
end

function GraphQLDirective:toConfig()
	return {
		name = self.name,
		description = self.description,
		locations = self.locations,
		args = argsToArgsConfig(self.args),
		isRepeatable = self.isRepeatable,
		extensions = self.extensions,
		astNode = self.astNode,
	}
end

function GraphQLDirective:__tostring()
	return self:toString()
end

function GraphQLDirective:toString()
	return "@" .. self.name
end

function GraphQLDirective:toJSON()
	return self:toString()
end

local graphQLDirective = GraphQLDirective.new({
	name = "include",
	description = "Directs the executor to include this field or fragment only when the `if` argument is true.",
	locations = {
		DirectiveLocation.FIELD,
		DirectiveLocation.FRAGMENT_SPREAD,
		DirectiveLocation.INLINE_FRAGMENT,
	},
	args = Map.new({
		{
			"if",
			{
				type = GraphQLNonNull.new(GraphQLBoolean),
				description = "Included when true.",
			},
		},
	}),
})

local graphQLDirective2 = GraphQLDirective.new({
	name = "skip",
	description = "Directs the executor to skip this field or fragment when the `if` argument is true.",
	locations = {
		DirectiveLocation.FIELD,
		DirectiveLocation.FRAGMENT_SPREAD,
		DirectiveLocation.INLINE_FRAGMENT,
	},
	args = Map.new({
		{
			"if",
			{
				type = GraphQLNonNull.new(GraphQLBoolean),
				description = "Skipped when true.",
			},
		},
	}),
})

local graphQLDirective3 = GraphQLDirective.new({
	name = "deprecated",
	description = "Marks an element of a GraphQL schema as no longer supported.",
	locations = {
		DirectiveLocation.FIELD_DEFINITION,
		DirectiveLocation.ARGUMENT_DEFINITION,
		DirectiveLocation.INPUT_FIELD_DEFINITION,
		DirectiveLocation.ENUM_VALUE,
	},
	args = Map.new({
		{
			"reason",
			{
				type = GraphQLString,
				description = "Explains why this element was deprecated, usually also including a suggestion for how to access supported similar data. Formatted using the Markdown syntax, as specified by [CommonMark](https://commonmark.org/).",
				defaultValue = "No longer supported",
			},
		},
	}),
})

local graphQLDirective4 = GraphQLDirective.new({
	name = "specifiedBy",
	description = "Exposes a URL that specifies the behaviour of this scalar.",
	locations = { DirectiveLocation.SCALAR },
	args = Map.new({
		{
			"url",
			{
				type = GraphQLNonNull.new(GraphQLString),
				description = "The URL that specifies the behaviour of this scalar.",
			},
		},
	}),
})

local specifiedDirectives = Object.freeze({
	graphQLDirective,
	graphQLDirective2,
	graphQLDirective3,
	graphQLDirective4,
})

local function isSpecifiedDirective(directive)
	return Array.some(specifiedDirectives, function(specifiedDirective): boolean
		local name = specifiedDirective.name

		return name == directive.name
	end)
end

return {
	isDirective = isDirective,
	assertDirective = assertDirective,
	GraphQLDirective = GraphQLDirective,
	GraphQLIncludeDirective = graphQLDirective,
	GraphQLSkipDirective = graphQLDirective2,
	DEFAULT_DEPRECATION_REASON = "No longer supported",
	GraphQLDeprecatedDirective = graphQLDirective3,
	GraphQLSpecifiedByDirective = graphQLDirective4,
	specifiedDirectives = specifiedDirectives,
	isSpecifiedDirective = isSpecifiedDirective,
}