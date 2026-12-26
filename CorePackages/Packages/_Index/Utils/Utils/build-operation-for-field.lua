local Package = script.Parent.Parent
local LuauPolyfill = require(Package.LuauPolyfill)
local Array = LuauPolyfill.Array
local Boolean = LuauPolyfill.Boolean
local Map = LuauPolyfill.Map
local Object = LuauPolyfill.Object

local BuildOperationForField = {}
local GraphQL = require(Package.GraphQL)

local isObjectType = GraphQL.isObjectType
local getNamedType = GraphQL.getNamedType
local isUnionType = GraphQL.isUnionType

local isNonNullType = GraphQL.isNonNullType

local isScalarType = GraphQL.isScalarType

local isListType = GraphQL.isListType

local isInterfaceType = GraphQL.isInterfaceType
local isEnumType = GraphQL.isEnumType
local Kind = GraphQL.Kind

local rootTypes = require(script.Parent.rootTypes)

local getDefinedRootType = rootTypes.getDefinedRootType
local getRootTypeNames = rootTypes.getRootTypeNames

local buildOperationAndCollectVariables
local resolveVariable
local hasCircularRef
local resolveField

local selectionSet = {}

local variables = {}
local map = Map.new()
local function addOperationVariable(variable) -- 2 equivalent calls inferred from this helper
	table.insert(variables, variable)
end
local function resetOperationVariables() -- 2 equivalent calls inferred from this helper
	variables = {}
end
local function resetFieldMap() -- 2 equivalent calls inferred from this helper
	map = Map.new()
end

function BuildOperationForField.buildOperationNodeForField(data)
	local schema = data.schema
	local kind = data.kind
	local field = data.field
	local models = data.models
	local ignore = if data.ignore == nil then {} else data.ignore
	local depthLimit = data.depthLimit
	local circularReferenceDepth = data.circularReferenceDepth
	local argNames = data.argNames
	local selectedFields = data.selectedFields == nil or data.selectedFields
	resetOperationVariables() -- inferred equivalent call
	resetFieldMap() -- inferred equivalent call

	local rootTypeNames = getRootTypeNames(schema)

	local operationAndCollectVariables = buildOperationAndCollectVariables({
		schema = schema,
		fieldName = field,
		kind = kind,
		models = if Boolean.toJSBoolean(models) then models else {},

		ignore = ignore,
		depthLimit = if Boolean.toJSBoolean(depthLimit) then depthLimit else math.huge,

		circularReferenceDepth = Boolean.toJSBoolean(circularReferenceDepth) and circularReferenceDepth or 1,
		argNames = argNames,
		selectedFields = selectedFields,
		rootTypeNames = rootTypeNames,
	})

	operationAndCollectVariables.variableDefinitions = Array.concat({}, variables)
	resetOperationVariables() -- inferred equivalent call
	resetFieldMap() -- inferred equivalent call

	return operationAndCollectVariables
end

function buildOperationAndCollectVariables(data)
	local schema = data.schema
	local fieldName = data.fieldName
	local kind = data.kind
	local models = data.models
	local ignore = data.ignore
	local depthLimit = data.depthLimit
	local circularReferenceDepth = data.circularReferenceDepth
	local argNames = data.argNames
	local selectedFields = data.selectedFields
	local rootTypeNames = data.rootTypeNames

	local definedRootType = getDefinedRootType(schema, kind)

	local field = definedRootType:getFields():get(fieldName)

	local text = ("%s_%s"):format(tostring(fieldName), tostring(kind))

	if field and field.args then
		for _, arg in field.args do
			local name = arg.name

			if not argNames or Array.includes(argNames, name) then
				addOperationVariable(resolveVariable(arg, name)) -- inferred equivalent call
			end
		end
	end
	return {
		kind = Kind.OPERATION_DEFINITION,

		operation = kind,
		name = { kind = Kind.NAME, value = text },
		variableDefinitions = {},
		selectionSet = {
			kind = Kind.SELECTION_SET,
			selections = {
				resolveField({
					type = definedRootType,
					field = field,
					models = models,
					firstCall = true,
					path = {},
					ancestors = {},
					ignore = ignore,
					depthLimit = depthLimit,
					circularReferenceDepth = circularReferenceDepth,
					schema = schema,
					depth = 0,
					argNames = argNames,
					selectedFields = selectedFields,
					rootTypeNames = rootTypeNames,
				}),
			},
		},
	}
end
local function resolveSelectionSet(data)
	local parent = data.parent
	local parent2 = data.type
	local models = data.models
	local firstCall = data.firstCall
	local path = data.path
	local ancestors = data.ancestors
	local ignore = data.ignore
	local depthLimit = data.depthLimit
	local circularReferenceDepth = data.circularReferenceDepth
	local schema = data.schema
	local depth = data.depth
	local argNames = data.argNames
	local selectedFields = data.selectedFields
	local rootTypeNames = data.rootTypeNames

	if typeof(selectedFields) == "boolean" and depthLimit < depth then
		return
	end

	if Boolean.toJSBoolean(isUnionType(parent2)) then
		local types = parent2:getTypes()

		return {
			kind = Kind.SELECTION_SET,
			selections = Array.filter(
				Array.map(
					Array.filter(types, function(kind)
						return not hasCircularRef(
							Array.concat({}, ancestors, { kind }),
							{ depth = circularReferenceDepth }
						)
					end),
					function(kind)
						return {
							kind = Kind.INLINE_FRAGMENT,
							typeCondition = {
								kind = Kind.NAMED_TYPE,
								name = { kind = Kind.NAME, value = kind.name },
							},
							selectionSet = resolveSelectionSet({
								parent = parent2,
								type = kind,
								models = models,
								path = path,
								ancestors = ancestors,
								ignore = ignore,
								depthLimit = depthLimit,
								circularReferenceDepth = circularReferenceDepth,
								schema = schema,
								depth = depth,
								argNames = argNames,
								selectedFields = selectedFields,
								rootTypeNames = rootTypeNames,
							}),
						}
					end
				),
				function(p)
					return typeof(p) == "table"
						and p.selectionSet ~= selectionSet
						and typeof(p.selectionSet) == "table"
						and typeof(p.selectionSet.selections) == "table"
						and #p.selectionSet.selections > 0
				end
			),
		}
	end

	if Boolean.toJSBoolean(isInterfaceType(parent2)) then
		local filtered = Array.filter(schema:getTypeMap():values(), function(object)
			local objectType = isObjectType(object)
			if Boolean.toJSBoolean(objectType) then
				return (Array.includes(object:getInterfaces(), parent2))
			end
			return objectType
		end)
		return {
			kind = Kind.SELECTION_SET,
			selections = Array.filter(
				Array.map(
					Array.filter(filtered, function(p)
						return not hasCircularRef(
							Array.concat({}, ancestors, { p }),
							{ depth = circularReferenceDepth }
						)
					end),
					function(kind)
						return {
							kind = Kind.INLINE_FRAGMENT,
							typeCondition = {
								kind = Kind.NAMED_TYPE,
								name = { kind = Kind.NAME, value = kind.name },
							},
							selectionSet = resolveSelectionSet({
								parent = parent2,
								type = kind,
								models = models,
								path = path,
								ancestors = ancestors,
								ignore = ignore,
								depthLimit = depthLimit,
								circularReferenceDepth = circularReferenceDepth,
								schema = schema,
								depth = depth,
								argNames = argNames,
								selectedFields = selectedFields,
								rootTypeNames = rootTypeNames,
							}),
						}
					end
				),
				function(p): boolean
					if
						typeof(p) == "table"
						and p.selectionSet ~= selectionSet
						and typeof(p.selectionSet) == "table"
						and typeof(p.selectionSet.selections) == "table"
					then
						return #p.selectionSet.selections > 0
					end
					return false
				end
			),
		}
	end

	local toJSBoolean = Boolean.toJSBoolean
	local objectType = isObjectType(parent2)
	if toJSBoolean(
		if Boolean.toJSBoolean(objectType) then not Boolean.toJSBoolean(rootTypeNames:has(parent2.name)) else objectType
	) then
		local includes = Array.includes(ignore, parent2.name)
		local includes2 = Boolean.toJSBoolean(includes) and includes or Array.includes(
			ignore,
			("%s.%s"):format(parent.name, tostring(path[#path]))
		)

		local includes3 = Array.includes(models, parent2.name)

		local booleanToJSBoolean = Boolean.toJSBoolean
		local v = not Boolean.toJSBoolean(firstCall) and includes3
		if booleanToJSBoolean(
			if Boolean.toJSBoolean(v) then not Boolean.toJSBoolean(includes2) else v
		) then
			return {
				kind = Kind.SELECTION_SET,
				selections = { { kind = Kind.FIELD, name = { kind = Kind.NAME, value = "id" } } },
			}
		end

		local fields = parent2:getFields()

		return {
			kind = Kind.SELECTION_SET,
			selections = Array.filter(
				Array.map(
					Array.filter(fields:keys(), function(p)
						return not hasCircularRef(
							Array.concat(
								{},
								ancestors,
								{ getNamedType(fields:get(p).type) }
							),
							{ depth = circularReferenceDepth }
						)
					end),
					function(p)
						local selectedFields2 = typeof(selectedFields) ~= "table" or selectedFields[tostring(p)]

						if Boolean.toJSBoolean(selectedFields2) then
							return resolveField({
								type = parent2,
								field = fields:get(p),

								models = models,
								path = Array.concat({}, path, { p }),

								ancestors = ancestors,
								ignore = ignore,
								depthLimit = depthLimit,
								circularReferenceDepth = circularReferenceDepth,
								schema = schema,
								depth = depth,
								argNames = argNames,
								selectedFields = selectedFields2,
								rootTypeNames = rootTypeNames,
							})
						end

						return selectionSet
					end
				),
				function(p)
					if p == nil or p == selectionSet then
						return false
					elseif Array.indexOf(Object.keys(p), "selectionSet") ~= -1 then
						return Boolean.toJSBoolean(
							if typeof(p.selectionSet) == "table" and typeof(p.selectionSet.selections) == "table" then #p.selectionSet.selections else nil
						)
					end

					return true
				end
			),
		}
	end

	return nil
end

function resolveVariable(arg, name: string?)
	local function resolveVariableType(kind)
		if Boolean.toJSBoolean(isListType(kind)) then
			return { kind = Kind.LIST_TYPE, type = resolveVariableType(kind.ofType) }
		end
		if Boolean.toJSBoolean(isNonNullType(kind)) then
			return {
				kind = Kind.NON_NULL_TYPE,

				type = resolveVariableType(kind.ofType),
			}
		end
		return { kind = Kind.NAMED_TYPE, name = { kind = Kind.NAME, value = kind.name } }
	end
	return {
		kind = Kind.VARIABLE_DEFINITION,
		variable = {
			kind = Kind.VARIABLE,
			name = { kind = Kind.NAME, value = Boolean.toJSBoolean(name) and name or arg.name },
		},
		type = resolveVariableType(arg.type),
	}
end
local function getArgumentName(name: string, path)
	return Array.join(Array.concat({}, path, { name }), "_")
end

function resolveField(data)
	local parent = data.type
	local field = data.field
	local models = data.models
	local firstCall = data.firstCall
	local path = data.path
	local ancestors = data.ancestors
	local ignore = data.ignore
	local depthLimit = data.depthLimit
	local circularReferenceDepth = data.circularReferenceDepth
	local schema = data.schema
	local depth = data.depth
	local argNames = data.argNames
	local selectedFields = data.selectedFields
	local rootTypeNames = data.rootTypeNames
	local namedType = getNamedType(field.type)
	local filtered = {}
	local flag = false

	if Boolean.toJSBoolean(field.args) and #field.args ~= 0 then
		filtered = Array.filter(
			Array.map(field.args, function(arg)
				local argumentName = getArgumentName(arg.name, path)

				if if argNames then not Array.includes(argNames, argumentName) else Boolean.toJSBoolean(argNames) then
					if Boolean.toJSBoolean(isNonNullType(arg.type)) then
						flag = true
					end
					return nil
				end
				if not Boolean.toJSBoolean(firstCall) then
					addOperationVariable(resolveVariable(arg, argumentName)) -- inferred equivalent call
				end
				return {
					kind = Kind.ARGUMENT,
					name = { kind = Kind.NAME, value = arg.name },
					value = {
						kind = Kind.VARIABLE,
						name = { kind = Kind.NAME, value = getArgumentName(arg.name, path) },
					},
				}
			end),
			Boolean.toJSBoolean
		)
	end

	if Boolean.toJSBoolean(flag) then
		return nil
	end

	local path2 = Array.concat({}, path, { field.name })

	local joined = Array.join(path2, ".")
	local name = field.name

	local toJSBoolean = Boolean.toJSBoolean
	local has = map:has(joined)
	if toJSBoolean(
		if Boolean.toJSBoolean(has) then map:get(joined) ~= tostring(field.type) else has
	) then
		local text = tostring(field.type):gsub("!", "NonNull")
		name ..= text
	end

	map:set(joined, tostring(field.type))
	if not Boolean.toJSBoolean(isScalarType(namedType)) and not Boolean.toJSBoolean(isEnumType(namedType)) then
		local selectionSet2 = resolveSelectionSet({
			parent = parent,
			type = namedType,
			models = models,
			firstCall = firstCall,
			path = path2,
			ancestors = Array.concat({}, ancestors, { parent }),
			ignore = ignore,
			depthLimit = depthLimit,
			circularReferenceDepth = circularReferenceDepth,
			schema = schema,
			depth = depth + 1,
			argNames = argNames,
			selectedFields = selectedFields,
			rootTypeNames = rootTypeNames,
		})
		local selectionSet3 = if Boolean.toJSBoolean(selectionSet2) then selectionSet2 else nil

		return Object.assign(
			{},
			{ kind = Kind.FIELD, name = { kind = Kind.NAME, value = field.name } },
			name ~= field.name and { alias = { kind = Kind.NAME, value = name } },
			{
				selectionSet = Boolean.toJSBoolean(selectionSet3) and selectionSet3 or selectionSet,
				arguments = filtered,
			}
		)
	end

	return Object.assign(
		{},
		{ kind = Kind.FIELD, name = { kind = Kind.NAME, value = field.name } },
		name ~= field.name and { alias = { kind = Kind.NAME, value = name } },
		{ arguments = filtered }
	)
end

function hasCircularRef(list, p): boolean
	local v = if p ~= nil then p else { depth = 1 }
	local item = list[#list]

	if Boolean.toJSBoolean(isScalarType(item)) then
		return false
	end

	local len = #Array.filter(list, function(item2)
		return item2.name == item.name
	end)

	return v.depth < len
end
return BuildOperationForField