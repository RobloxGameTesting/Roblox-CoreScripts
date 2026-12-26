-- 2 of 3 functions are the same as in GraphQL 15.6.3 (Roblox/graphql-lua, MIT) and take their names from there; others: the main chunk

local Package = script.Parent.Parent.Parent
local GraphQLError = require(Package.error.GraphQLError).GraphQLError
local language = Package.language
local Kind = require(language.kinds).Kind
local predicates = require(language.predicates)
local isTypeDefinitionNode = predicates.isTypeDefinitionNode
local isTypeExtensionNode = predicates.isTypeExtensionNode
local directives = require(Package.type.directives)
local specifiedDirectives = directives.specifiedDirectives

local UniqueDirectivesPerLocationRule = {}

function UniqueDirectivesPerLocationRule.UniqueDirectivesPerLocationRule(context)
	local uniqueDirectiveMap = {}

	local schema = context:getSchema()
	local definedDirectives = if schema then schema:getDirectives() else specifiedDirectives
	for _, directive in ipairs(definedDirectives) do
		uniqueDirectiveMap[directive.name] = not directive.isRepeatable
	end

	local astDefinitions = context:getDocument().definitions
	for _, def in ipairs(astDefinitions) do
		if def.kind == Kind.DIRECTIVE_DEFINITION then
			uniqueDirectiveMap[def.name.value] = not def.repeatable
		end
	end

	local schemaDirectives = {}
	local typeDirectivesMap = {}

	return {
		enter = function(_self, node)
			if node.directives == nil then
				return
			end

			local seenDirectives

			if node.kind == Kind.SCHEMA_DEFINITION or node.kind == Kind.SCHEMA_EXTENSION then
				seenDirectives = schemaDirectives
			elseif isTypeDefinitionNode(node) or isTypeExtensionNode(node) then
				local typeName = node.name.value
				seenDirectives = typeDirectivesMap[typeName]
				if seenDirectives == nil then
					seenDirectives = {}
					typeDirectivesMap[typeName] = seenDirectives
				end
			else
				seenDirectives = {}
			end

			for _, directive in ipairs(node.directives) do
				local directiveName = directive.name.value

				if uniqueDirectiveMap[directiveName] then
					if seenDirectives[directiveName] then
						context:reportError(
							GraphQLError.new(
								('The directive "@%s" can only be used once at this location.'):format(
									directiveName
								),
								{ seenDirectives[directiveName], directive }
							)
						)
					else
						seenDirectives[directiveName] = directive
					end
				end
			end
		end,
	}
end

return UniqueDirectivesPerLocationRule