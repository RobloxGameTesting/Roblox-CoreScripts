-- 4 of 5 functions are the same as in GraphQL 15.6.3 (Roblox/graphql-lua, MIT) and take their names from there; others: the main chunk

local Package = script.Parent.Parent.Parent
local parent = Package.Parent
local LuauPolyfill = require(parent.LuauPolyfill)
local Array = LuauPolyfill.Array
local Object = LuauPolyfill.Object

local GraphQLError = require(Package.error.GraphQLError).GraphQLError
local language = Package.language
local jsutils = Package.jsutils
local didYouMean = require(jsutils.didYouMean).didYouMean
local suggestionList = require(jsutils.suggestionList).suggestionList
local Kind = require(language.kinds).Kind
local specifiedDirectives = require(Package.type.directives).specifiedDirectives

local exports = {}

function exports.KnownArgumentNamesRule(context)
	return Object.assign({}, exports.KnownArgumentNamesOnDirectivesRule(context), {
		Argument = function(_self, argNode)
			local argDef = context:getArgument()
			local fieldDef = context:getFieldDef()
			local parentType = context:getParentType()

			if not argDef and fieldDef and parentType then
				local argName = argNode.name.value
				local knownArgsNames = Array.map(fieldDef.args, function(arg)
					return arg.name
				end)
				local suggestions = suggestionList(argName, knownArgsNames)
				context:reportError(
					GraphQLError.new(
						('Unknown argument "%s" on field "%s.%s".'):format(
							argName,
							parentType.name,
							fieldDef.name
						) .. didYouMean(suggestions),
						argNode
					)
				)
			end
		end,
	})
end

function exports.KnownArgumentNamesOnDirectivesRule(context)
	local directiveArgs = {}

	local schema = context:getSchema()
	local definedDirectives = specifiedDirectives
	if schema then
		definedDirectives = schema:getDirectives()
	end
	for _, directive in ipairs(definedDirectives) do
		directiveArgs[directive.name] = Array.map(directive.args, function(arg)
			return arg.name
		end)
	end

	local astDefinitions = context:getDocument().definitions
	for _, def in ipairs(astDefinitions) do
		if def.kind == Kind.DIRECTIVE_DEFINITION then
			local argsNodes = def.arguments or {}

			directiveArgs[def.name.value] = Array.map(argsNodes, function(argsNode)
				return argsNode.name.value
			end)
		end
	end

	return {
		Directive = function(_self, directiveNode): boolean
			local directiveName = directiveNode.name.value
			local knownArgs = directiveArgs[directiveName]

			if directiveNode.arguments and knownArgs then
				for _, argNode in ipairs(directiveNode.arguments) do
					local argName = argNode.name.value
					if Array.indexOf(knownArgs, argName) == -1 then
						local suggestions = suggestionList(argName, knownArgs)
						context:reportError(
							GraphQLError.new(
								('Unknown argument "%s" on directive "@%s".'):format(
									argName,
									directiveName
								) .. didYouMean(suggestions),
								argNode
							)
						)
					end
				end
			end

			return false
		end,
	}
end

return exports