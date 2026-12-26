local Package = script.Parent.Parent
local LuauPolyfill = require(Package.LuauPolyfill)
local Array = LuauPolyfill.Array
local Boolean = LuauPolyfill.Boolean
local Map = LuauPolyfill.Map
local Object = LuauPolyfill.Object
local Set = LuauPolyfill.Set

local Prune = {}
local GraphQL = require(Package.GraphQL)

local getNamedType = GraphQL.getNamedType
local isObjectType = GraphQL.isObjectType
local isInterfaceType = GraphQL.isInterfaceType
local isUnionType = GraphQL.isUnionType
local isInputObjectType = GraphQL.isInputObjectType

local isSpecifiedScalarType = GraphQL.isSpecifiedScalarType
local isScalarType = GraphQL.isScalarType
local isEnumType = GraphQL.isEnumType

local types = require(script.Parent.types)

local mapSchema = require(script.Parent.mapSchema).mapSchema
local MapperKind = require(script.Parent.Interfaces).MapperKind
local getRootTypes = require(script.Parent.rootTypes).getRootTypes
local getImplementingTypes = require(script.Parent["get-implementing-types"]).getImplementingTypes

local String = LuauPolyfill.String

local visitSchema
local visitQueue
local getDirectivesArgumentsTypeNames

function Prune.pruneSchema(p, p2)
	local v = if p2 ~= nil then p2 else {}

	local skipEmptyCompositeTypePruning = v.skipEmptyCompositeTypePruning
	local skipEmptyUnionPruning = v.skipEmptyUnionPruning
	local skipPruning = v.skipPruning
	local skipUnimplementedInterfacesPruning = v.skipUnimplementedInterfacesPruning
	local skipUnusedTypesPruning = v.skipUnusedTypesPruning

	local v2 = p
	local names
	repeat
		local result = visitSchema(v2)

		if skipPruning then
			local list = {}

			for _, kind in v2:getTypeMap() do
				local entry = kind[1]

				if String.startsWith(entry, "__") then
					continue
				end

				local kind2 = v2:getType(entry)

				if kind2 and skipPruning(kind2) then
					table.insert(list, entry)
				end
			end
			result = visitQueue(list, v2, result)
		end
		names = {}
		v2 = mapSchema(v2, {
			[MapperKind.TYPE] = function(data)
				if
					not Boolean.toJSBoolean(result:has(data.name))
					and not Boolean.toJSBoolean(isSpecifiedScalarType(data))
				then
					if
						isUnionType(data)
						or isInputObjectType(data)
						or isInterfaceType(data)
						or isObjectType(data)
						or isScalarType(data)
					then
						if Boolean.toJSBoolean(skipUnusedTypesPruning) then
							return data
						end

						if isUnionType(data) and skipEmptyUnionPruning and not Boolean.toJSBoolean(
							#data.getTypes(data)
						) then
							return data
						end

						if
							(isInputObjectType(data) or isInterfaceType(data) or isObjectType(data))
							and skipEmptyCompositeTypePruning
							and not Boolean.toJSBoolean(#data.getFields(data):keys())
						then
							return data
						end

						if isInterfaceType(data) and skipUnimplementedInterfacesPruning then
							return data
						end
					end

					table.insert(names, data.name)
					result:delete(data.name)

					return Object.None
				end

				return data
			end,
		})
	until #names == 0

	return v2
end

function visitSchema(node)
	local names = {}

	for _, rootType in getRootTypes(node) do
		table.insert(names, rootType.name)
	end
	return visitQueue(names, node)
end

function visitQueue(node, object, p)
	local v = if p ~= nil then p else Set.new()

	local map = Map.new()

	while #node ~= 0 do
		local v2 = table.remove(node)

		if v:has(v2) and map[v2] ~= true then
			continue
		end

		local kind = object:getType(v2)

		if not Boolean.toJSBoolean(kind) or not kind then
			continue
		end
		if Boolean.toJSBoolean(isUnionType(kind)) then
			node = Array.concat(
				node,
				Array.map(kind:getTypes(), function(kind)
					return kind.name
				end)
			)
		end

		if isInterfaceType(kind) and map[v2] == true then
			node = Array.concat(node, getImplementingTypes(kind.name, object))

			map[tostring(v2)] = false
		end
		if Boolean.toJSBoolean(isEnumType(kind)) then
			node = Array.concat(
				node,
				Array.flatMap(kind:getValues(), function(value)
					if value.astNode then
						return getDirectivesArgumentsTypeNames(object, value.astNode)
					end
					return {}
				end)
			)
		end

		if kind.getInterfaces ~= nil then
			node = Array.concat(
				node,
				Array.map(kind:getInterfaces(), function(interface)
					return interface.name
				end)
			)
		end

		if kind.getFields ~= nil then
			local fields = kind:getFields()

			local entries = fields:entries()

			if #entries == 0 then
				continue
			end

			for _, entry in entries do
				local entry2 = entry[2]

				if Boolean.toJSBoolean(isObjectType(kind)) then
					node = Array.concat(
						node,
						Array.flatMap(entry2.args, function(arg)
							local v = { getNamedType(arg.type).name }
							if arg.astNode then
								v = Array.concat(v, getDirectivesArgumentsTypeNames(object, arg.astNode))
							end
							return v
						end)
					)
				end

				local namedType = getNamedType(entry2.type)
				table.insert(node, namedType.name)
				if Boolean.toJSBoolean(entry2.astNode) then
					node = Array.concat(node, getDirectivesArgumentsTypeNames(object, entry2.astNode))
				end

				if isInterfaceType(namedType) and not map:has(namedType.name) then
					map[tostring(namedType.name)] = true
				end
			end
		end

		if Boolean.toJSBoolean(kind.astNode) then
			node = Array.concat(node, getDirectivesArgumentsTypeNames(object, kind.astNode))
		end

		v:add(v2)
	end

	return v
end

function getDirectivesArgumentsTypeNames(object, astNode)
	return Array.flatMap(astNode.directives or {}, function(directive)
		local directive2 = object:getDirective(directive.name.value)
		local args = if typeof(directive2) == "table" then directive2.args else nil
		local mapped = if args ~= nil
			then Array.map(args, function(arg)
				return getNamedType(arg.type).name
			end)
			else nil

		return if mapped ~= nil then mapped else {}
	end)
end

return Prune