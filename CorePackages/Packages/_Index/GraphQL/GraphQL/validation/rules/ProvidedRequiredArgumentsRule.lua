-- 5 of 6 functions are the same as in GraphQL 15.6.3 (Roblox/graphql-lua, MIT) and take their names from there; others: the main chunk

local Package = script.Parent.Parent.Parent
local jsutils = Package.jsutils
local parent = Package.Parent
local LuauPolyfill = require(parent.LuauPolyfill)
local Array = LuauPolyfill.Array
local Object = LuauPolyfill.Object

local inspect = require(jsutils.inspect).inspect
local keyMap = require(jsutils.keyMap).keyMap
local GraphQLError = require(Package.error.GraphQLError).GraphQLError
local language = Package.language
local Kind = require(language.kinds).Kind
local print_ = require(language.printer).print
local definition = require(Package.type.definition)
local isType = definition.isType
local isRequiredArgument = definition.isRequiredArgument
local directives = require(Package.type.directives)
local specifiedDirectives = directives.specifiedDirectives

local exports = {}

function exports.ProvidedRequiredArgumentsRule(context)
	return Object.assign({}, exports.ProvidedRequiredArgumentsOnDirectivesRule(context), {
		Field = {
			leave = function(_self, fieldNode)
				local fieldDef = context:getFieldDef()
				if not fieldDef then
					return false
				end

				local argNodes = fieldNode.arguments or {}
				local argNodeMap = keyMap(argNodes, function(p)
					return p.name.value
				end)
				for _, argDef in ipairs(fieldDef.args) do
					local argNode = argNodeMap[argDef.name]
					if not argNode and isRequiredArgument(argDef) then
						local argTypeStr = inspect(argDef.type)
						context:reportError(
							GraphQLError.new(
								('Field "%s" argument "%s" of type "%s" is required, but it was not provided.'):format(
									fieldDef.name,
									argDef.name,
									argTypeStr
								),
								fieldNode
							)
						)
					end
				end
			end,
		},
	})
end

function exports.ProvidedRequiredArgumentsOnDirectivesRule(context)
	local requiredArgsMap = {}

	local schema = context:getSchema()
	local definedDirectives = specifiedDirectives
	if schema then
		definedDirectives = schema:getDirectives()
	end
	for _, directive in ipairs(definedDirectives) do
		requiredArgsMap[directive.name] = keyMap(
			Array.filter(directive.args, isRequiredArgument),
			function(p)
				return p.name
			end
		)
	end

	local astDefinitions = context:getDocument().definitions
	for _, def in ipairs(astDefinitions) do
		if def.kind == Kind.DIRECTIVE_DEFINITION then
			local argNodes = def.arguments or {}

			requiredArgsMap[def.name.value] = keyMap(
				Array.filter(argNodes, isRequiredArgumentNode),
				function(p)
					return p.name.value
				end
			)
		end
	end

	return {
		Directive = {
			leave = function(_self, directiveNode)
				local directiveName = directiveNode.name.value
				local requiredArgs = requiredArgsMap[directiveName]

				if requiredArgs then
					local argNodes = directiveNode.arguments or {}
					local argNodeMap = keyMap(argNodes, function(p)
						return p.name.value
					end)
					for _, argName in ipairs(Object.keys(requiredArgs)) do
						if not argNodeMap[argName] then
							local argType = requiredArgs[argName].type
							local argTypeStr = isType(argType) and inspect(argType) or print_(argType)

							context:reportError(
								GraphQLError.new(
									('Directive "@%s" argument "%s" of type "%s" is required, but it was not provided.'):format(
										directiveName,
										argName,
										argTypeStr
									),
									directiveNode
								)
							)
						end
					end
				end
			end,
		},
	}
end

function isRequiredArgumentNode(arg): boolean
	return arg.type.kind == Kind.NON_NULL_TYPE and arg.defaultValue == nil
end

return exports