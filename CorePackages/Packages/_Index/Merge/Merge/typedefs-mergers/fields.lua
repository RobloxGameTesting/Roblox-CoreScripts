-- 5 of 6 functions are the same as in Merge 0.3.2 (Roblox, MIT) and take their names from there; others: the main chunk

local Package = script.Parent.Parent.Parent
local LuauPolyfill = require(Package.LuauPolyfill)
local Array = LuauPolyfill.Array
local Boolean = LuauPolyfill.Boolean
local Error = LuauPolyfill.Error

local Fields = {}

local mergetypedefs_types = require(script.Parent["merge-typedefs_types"])

local GraphQL = require(Package.GraphQL)

local utils = require(script.Parent.utils)

local extractType = utils.extractType
local isWrappingTypeNode = utils.isWrappingTypeNode
local isListTypeNode = utils.isListTypeNode
local isNonNullTypeNode = utils.isNonNullTypeNode
local printTypeNode = utils.printTypeNode

local mergeDirectives = require(script.Parent.directives).mergeDirectives
local compareNodes = require(Package.Utils).compareNodes
local mergeArguments = require(script.Parent.arguments).mergeArguments

local preventConflicts
local safeChangeForFieldType

local function fieldAlreadyExists(fieldsArr, otherField, config): boolean
	local result = Array.find(fieldsArr, function(p)
		return p.name.value == otherField.name.value
	end)

	if result and (not config or not Boolean.toJSBoolean(config.ignoreFieldConflicts)) then
		local t1 = extractType(result.type)
		local t2 = extractType(otherField.type)
		if t1.name.value ~= t2.name.value then
			error(
				Error.new(
					('Field "%s" already defined with a different type. Declared as "%s", but you tried to override with "%s"'):format(
						tostring(otherField.name.value),
						tostring(t1.name.value),
						tostring(t2.name.value)
					)
				)
			)
		end
	end
	return not not Boolean.toJSBoolean(result)
end
function Fields.mergeFields(type_, f1_, f2_, config)
	local result = {}
	if f2_ ~= nil then
		result = Array.concat(result, f2_)
	end

	if f1_ ~= nil then
		for _, field in f1_ do
			if Boolean.toJSBoolean(fieldAlreadyExists(result, field, config)) then
				local existing = Array.find(result, function(p)
					return p.name.value == field.name.value
				end)

				if not config or not Boolean.toJSBoolean(config.ignoreFieldConflicts) then
					if config and Boolean.toJSBoolean(config.throwOnConflict) then
						preventConflicts(type_, existing, field, false)
					else
						preventConflicts(type_, existing, field, true)
					end

					local toJSBoolean = Boolean.toJSBoolean
					local ref = isNonNullTypeNode(field.type)
					if toJSBoolean(
						if Boolean.toJSBoolean(ref) then not Boolean.toJSBoolean(isNonNullTypeNode(existing.type)) else ref
					) then
						existing.type = field.type
					end
				end

				existing.arguments = mergeArguments(
					if Boolean.toJSBoolean(field.arguments) then field.arguments else {},
					if Boolean.toJSBoolean(existing.arguments) then existing.arguments else {},
					config
				)
				existing.directives = mergeDirectives(field.directives, existing.directives, config)

				if Boolean.toJSBoolean(field.description) then
					existing.description = field.description
				else
					existing.description = existing.description
				end
			else
				table.insert(result, field)
			end
		end
	end

	if config and Boolean.toJSBoolean(config.sort) then
		Array.sort(result, compareNodes)
	end

	if config and config.exclusions then
		local exclusions = config.exclusions
		return Array.filter(result, function(field)
			return not Boolean.toJSBoolean(
				Array.includes(exclusions, ("%s.%s"):format(tostring(type_.name.value), tostring(field.name.value)))
			)
		end)
	end
	return result
end

function preventConflicts(type_, a, b, ignoreNullability_: boolean?)
	local ignoreNullability = ignoreNullability_ ~= nil and ignoreNullability_
	local aType = printTypeNode(a.type)
	local bType = printTypeNode(b.type)

	if aType ~= bType and not Boolean.toJSBoolean(safeChangeForFieldType(a.type, b.type, ignoreNullability)) then
		error(
			Error.new(
				("Field '%s.%s' changed type from '%s' to '%s'"):format(
					tostring(type_.name.value),
					tostring(a.name.value),
					tostring(aType),
					tostring(bType)
				)
			)
		)
	end
end

function safeChangeForFieldType(oldType, newType, ignoreNullability_: boolean?)
	local ignoreNullability = ignoreNullability_ ~= nil and ignoreNullability_

	if
		not Boolean.toJSBoolean(isWrappingTypeNode(oldType))
		and not Boolean.toJSBoolean(isWrappingTypeNode(newType))
	then
		if typeof(oldType) == "table" and #oldType == 0 and typeof(newType) == "table" and #newType == 0 then
			return true
		end

		return tostring(oldType) == tostring(newType)
	end
	if Boolean.toJSBoolean(isNonNullTypeNode(newType)) then
		local ofType
		if Boolean.toJSBoolean(isNonNullTypeNode(oldType)) then
			ofType = oldType.type
		else
			ofType = oldType
		end

		return safeChangeForFieldType(ofType, newType.type)
	end

	if Boolean.toJSBoolean(isNonNullTypeNode(oldType)) then
		return safeChangeForFieldType(newType, oldType, ignoreNullability)
	end
	if Boolean.toJSBoolean(isListTypeNode(oldType)) then
		return isListTypeNode(newType) and safeChangeForFieldType(oldType.type, newType.type)
			or isNonNullTypeNode(newType) and safeChangeForFieldType(oldType, newType.type)
	end

	return false
end
return Fields