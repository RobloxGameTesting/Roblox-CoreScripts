-- 9 of 10 functions are the same as in ApolloClient 0.3.13 (Roblox/apollo-client-lua, MIT) and take their names from there; others: the main chunk

local Directives = {}

local parent = script.Parent.Parent.Parent
local parent2 = parent.Parent

local LuauPolyfill = require(parent2.LuauPolyfill)
local Array = LuauPolyfill.Array

local GraphQL = require(parent2.GraphQL)

local visit = GraphQL.visit

local invariant = require(parent.jsutils.invariant).invariant

local getInclusionDirectives

function Directives.shouldInclude(ref, variables)
	local directives = ref.directives

	if not directives or #directives == 0 then
		return true
	end
	return Array.every(getInclusionDirectives(directives), function(ref)
		local directive, ifArgument = ref.directive, ref.ifArgument
		local evaledValue

		if ifArgument.value.kind == "Variable" then
			evaledValue = variables ~= nil and variables[ifArgument.value.name.value]
			invariant(
				evaledValue ~= nil,
				("Invalid variable referenced in @%s directive."):format(directive.name.value)
			)
		else
			evaledValue = ifArgument.value.value
		end
		if directive.name.value == "skip" then
			return not evaledValue
		end
		return evaledValue
	end)
end

local function getDirectiveNames(root)
	local names = {}

	visit(root, {
		Directive = function(_self, node)
			table.insert(names, node.name.value)
		end,
	})

	return names
end
Directives.getDirectiveNames = getDirectiveNames

local function hasDirectives(names, root) -- 2 equivalent calls inferred from this helper
	return Array.some(getDirectiveNames(root), function(directiveName: string)
		return Array.indexOf(names, directiveName) > -1
	end)
end
Directives.hasDirectives = hasDirectives

function Directives.hasClientExports(document)
	return document ~= nil and hasDirectives({ "client" }, document) and hasDirectives({ "export" }, document) -- inferred equivalent call
end

local function isInclusionDirective(ref): boolean -- 1 equivalent call inferred from this helper
	local value = ref.name.value
	return value == "skip" or value == "include"
end

function getInclusionDirectives(directives)
	local result = {}

	if directives and #directives > 0 then
		Array.forEach(directives, function(directive)
			if not isInclusionDirective(directive) then -- inferred equivalent call
				return
			end

			local directiveArguments = directive.arguments
			local directiveName = directive.name.value

			if not directiveArguments or #directiveArguments ~= 1 then
				invariant(false, ("Incorrect number of arguments for the @%s directive."):format(directiveName))
			end

			local ifArgument = directiveArguments[1]

			if not ifArgument.name or ifArgument.name.value ~= "if" then
				invariant(false, ("Invalid argument for the @%s directive."):format(directiveName))
			end

			local ifValue = ifArgument.value

			if not ifValue or ifValue.kind ~= "Variable" and ifValue.kind ~= "BooleanValue" then
				invariant(
					false,
					("Argument for the @%s directive must be a variable or a boolean value."):format(directiveName)
				)
			end

			table.insert(result, { directive = directive, ifArgument = ifArgument })
		end)
	end
	return result
end
Directives.getInclusionDirectives = getInclusionDirectives

return Directives