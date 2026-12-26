-- 2 of 3 functions are the same as in GraphQL 15.6.3 (Roblox/graphql-lua, MIT) and take their names from there; others: the main chunk

local Array = require(script.Parent.Parent.Parent.LuauPolyfill).Array
local jsutilsDevAssert = require(script.Parent.Parent.jsutils.devAssert)
local devAssert = jsutilsDevAssert.devAssert
local source2 = require(script.Parent.Parent.language.source)

local ast = require(script.Parent.Parent.language.ast)

local parser = require(script.Parent.Parent.language.parser)

local kinds = require(script.Parent.Parent.language.kinds)
local Kind = kinds.Kind
local parse = parser.parse

local assertValidSDL = require(script.Parent.Parent.validation.validate).assertValidSDL

local schema = require(script.Parent.Parent.type.schema)

local GraphQLSchema = schema.GraphQLSchema
local typeDirectives = require(script.Parent.Parent.type.directives)
local specifiedDirectives = typeDirectives.specifiedDirectives

local extendSchema = require(script.Parent.extendSchema)
local extendSchemaImpl = extendSchema.extendSchemaImpl

local function buildASTSchema(documentAST, options)
	devAssert(
		documentAST ~= nil and documentAST.kind == Kind.DOCUMENT,
		"Must provide valid Document AST."
	)

	if options ~= nil and not options.assumeValid and not options.assumeValidSDL then
		assertValidSDL(documentAST)
	end

	local emptySchemaConfig = {
		description = nil,
		types = {},
		directives = {},
		extensions = nil,
		extensionASTNodes = {},
		assumeValid = false,
	}
	local config = extendSchemaImpl(emptySchemaConfig, documentAST, options)

	if config.astNode == nil then
		for _, type_ in ipairs(config.types) do
			if type_.name == "Query" then
				config.query = type_
			elseif type_.name == "Mutation" then
				config.mutation = type_
			elseif type_.name == "Subscription" then
				config.subscription = type_
			end
		end
	end

	local directives = config.directives

	for _, stdDirective in ipairs(specifiedDirectives) do
		if Array.every(directives, function(directive)
			return directive.name ~= stdDirective.name
		end) then
			table.insert(directives, stdDirective)
		end
	end

	return GraphQLSchema.new(config)
end

local function buildSchema(source, options)
	local document = parse(source, {
		noLocation = if options then options.noLocation else nil,
		experimentalFragmentVariables = if options then options.experimentalFragmentVariables else nil,
	})

	return buildASTSchema(document, {
		assumeValidSDL = if options then options.assumeValidSDL else nil,
		assumeValid = if options then options.assumeValid else nil,
	})
end

return {
	buildASTSchema = buildASTSchema,
	buildSchema = buildSchema,
	parse = parse,
}