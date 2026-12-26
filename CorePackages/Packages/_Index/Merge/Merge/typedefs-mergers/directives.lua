-- 10 of 11 functions are the same as in Merge 0.3.2 (Roblox, MIT) and take their names from there; others: the main chunk

local Package = script.Parent.Parent.Parent
local LuauPolyfill = require(Package.LuauPolyfill)
local Array = LuauPolyfill.Array
local Boolean = LuauPolyfill.Boolean
local Error = LuauPolyfill.Error
local Object = LuauPolyfill.Object

local Directives = {}
local GraphQL = require(Package.GraphQL)

local print_ = GraphQL.print

local mergetypedefs_types = require(script.Parent["merge-typedefs_types"])

local isSome = require(Package.Utils).isSome

local deduplicateLists

local function directiveAlreadyExists(directivesArr, otherDirective)
	return Boolean.toJSBoolean(Array.find(directivesArr, function(p)
		return p.name.value == otherDirective.name.value
	end))
end
local function nameAlreadyExists(name, locations) -- 1 equivalent call inferred from this helper
	return Array.some(locations, function(ref0): boolean
		local value = ref0.value
		return value == name.value
	end)
end
local function mergeArguments(a1, a2)
	local result = Array.concat({}, a2)

	for _, argument in a1 do
		local existingIndex = Array.findIndex(result, function(p)
			return p.name.value == argument.name.value
		end)

		if existingIndex > -1 then
			local existingArg = result[existingIndex]

			if existingArg.value.kind == "ListValue" then
				local source = existingArg.value.values
				local target = argument.value.values
				existingArg.value.values = deduplicateLists(source, target, function(targetVal, source): boolean
					local value = targetVal.value
					return not Boolean.toJSBoolean(value) or not Array.some(source, function(p)
						return p.value == value
					end)
				end)
			else
				existingArg.value = argument.value
			end
		else
			table.insert(result, argument)
		end
	end
	return result
end
local function deduplicateDirectives(directives) -- 1 equivalent call inferred from this helper
	return (Array.filter(
		Array.map(directives, function(directive, index, all)
			local firstAt = Array.findIndex(all, function(p)
				return p.name.value == directive.name.value
			end)
			if firstAt ~= index then
				local dup = all[firstAt]

				directive.arguments = mergeArguments(directive.arguments, dup.arguments)
				return nil
			end
			return directive
		end),
		isSome
	))
end

function Directives.mergeDirectives(d1_, d2_, config)
	local d1 = if d1_ ~= nil then d1_ else {}
	local d2 = if d2_ ~= nil then d2_ else {}

	local reverseOrder = config and config.reverseDirectives

	local asNext = if Boolean.toJSBoolean(reverseOrder) then d1 else d2

	local asFirst = if Boolean.toJSBoolean(reverseOrder) then d2 else d1

	local result = deduplicateDirectives(Array.concat({}, asNext)) -- inferred equivalent call

	for _, directive in asFirst do
		if Boolean.toJSBoolean(directiveAlreadyExists(result, directive)) then
			local existingDirectiveIndex = Array.findIndex(result, function(p)
				return p.name.value == directive.name.value
			end)

			local existingDirective = result[existingDirectiveIndex]
			result[existingDirectiveIndex].arguments = mergeArguments(
				Boolean.toJSBoolean(directive.arguments) and directive.arguments or {},
				Boolean.toJSBoolean(existingDirective.arguments) and existingDirective.arguments or {}
			)
		else
			table.insert(result, directive)
		end
	end
	return result
end

local function validateInputs(node, existingNode)
	local printedNode = print_(Object.assign({}, node, { description = Object.None }))
	local printedExistingNode = print_(Object.assign({}, existingNode, { description = Object.None }))

	local replaced1 = printedNode:gsub("directive @w*d*", ""):gsub(" on .*$", "")
	local replaced2 = printedExistingNode:gsub("directive @w*d*", ""):gsub(" on .*$", "")
	local sameArguments = replaced1 == replaced2

	if not Boolean.toJSBoolean(sameArguments) then
		error(
			Error.new(
				('Unable to merge GraphQL directive "%s". \nExisting directive:  \n\t%s \nReceived directive: \n\t%s'):format(
					tostring(node.name.value),
					tostring(printedExistingNode),
					tostring(printedNode)
				)
			)
		)
	end
end
function Directives.mergeDirective(node, existingNode)
	if existingNode then
		validateInputs(node, existingNode)
		return Object.assign({}, node, {
			locations = Array.concat(
				{},
				existingNode.locations,
				Array.filter(node.locations, function(location)
					return not nameAlreadyExists(location, existingNode.locations) -- inferred equivalent call
				end)
			),
		})
	end

	return node
end

function deduplicateLists(source, target, filterFn)
	return Array.concat(
		source,
		Array.filter(target, function(p)
			return filterFn(p, source)
		end)
	)
end
return Directives