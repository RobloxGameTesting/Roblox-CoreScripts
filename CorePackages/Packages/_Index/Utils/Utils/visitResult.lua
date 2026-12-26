local Package = script.Parent.Parent
local LuauPolyfill = require(Package.LuauPolyfill)
local Array = LuauPolyfill.Array
local Boolean = LuauPolyfill.Boolean
local Map = LuauPolyfill.Map
local Object = LuauPolyfill.Object
local Set = LuauPolyfill.Set

local VisitResult = {}

local getOperationASTFromRequest = require(script.Parent.getOperationASTFromRequest).getOperationASTFromRequest

local GraphQL = require(Package.GraphQL)

local Kind = GraphQL.Kind

local isListType = GraphQL.isListType
local getNullableType = GraphQL.getNullableType
local isAbstractType = GraphQL.isAbstractType
local isObjectType = GraphQL.isObjectType

local TypeNameMetaFieldDef = GraphQL.TypeNameMetaFieldDef

local SchemaMetaFieldDef = GraphQL.SchemaMetaFieldDef

local collectFields = require(script.Parent.collectFields)

local collectFields2 = collectFields.collectFields
local collectSubFields = collectFields.collectSubFields

local Interfaces = require(script.Parent.Interfaces)

local types = require(script.Parent.types)

local NULL = GraphQL.NULL

local visitRoot
local visitErrorsByType
local visitObjectValue
local sortErrorsByPathSegment
local updateObject
local addPathSegmentInfo
local visitFieldValue

local function visitData(node, callback, callback2)
	if Boolean.toJSBoolean(Array.isArray(node)) then
		return Array.map(node, function(p)
			return visitData(p, callback, callback2)
		end)
	end
	if typeof(node) == "table" then
		local v = if callback ~= nil then callback(node) else node

		if v ~= nil then
			for k in v do
				local entry = v[tostring(k)]

				v[k] = visitData(entry, callback, callback2)
			end
		end

		if callback2 ~= nil then
			return (callback2(v))
		end
		return v
	end
	return node
end
VisitResult.visitData = visitData
function VisitResult.visitErrors(node, callback)
	return Array.map(node, function(p)
		return callback(p)
	end)
end

function VisitResult.visitResult(self, node, object, p, p2)
	local reduced = Array.reduce(node.document.definitions, function(dict, value)
		if value.kind == Kind.FRAGMENT_DEFINITION then
			dict[tostring(value.name.value)] = value
		end
		return dict
	end, {})

	local variables = if Boolean.toJSBoolean(node.variables) then node.variables else {}

	local v = { segmentInfoMap = Map.new(), unpathedErrors = Set.new() }
	local data = self.data
	local errors = self.errors
	local flag = errors ~= nil and p2 ~= nil
	local operationAST = getOperationASTFromRequest(node)
	if data ~= nil and operationAST ~= nil then
		self.data = visitRoot(
			data,
			operationAST,
			object,
			reduced,
			variables,
			p,
			if Boolean.toJSBoolean(flag) then errors else nil,
			v
		)
	end

	if Boolean.toJSBoolean(errors ~= nil and p2) then
		self.errors = visitErrorsByType(errors, p2, v)
	end

	return self
end

function visitErrorsByType(errors, p, p2)
	local segmentInfoMap = p2.segmentInfoMap
	local unpathedErrors = p2.unpathedErrors

	local __unpathed = p.__unpathed

	return Array.map(errors, function(err)
		local separator = segmentInfoMap:get(err)
		local v = if separator == nil
			then err
			else Array.reduce(
				Array.reverse(Array.concat({}, separator)),
				function(p3, data)
					local name = data.type.name

					local entry = p[name]
					if entry == nil then
						return p3
					end
					local fn = entry[tostring(data.fieldName)]
					return if fn == nil then p3 else fn(p3, data.pathIndex)
				end,
				err
			)

		if Boolean.toJSBoolean(
			if Boolean.toJSBoolean(__unpathed) then unpathedErrors:has(err) else __unpathed
		) then
			return __unpathed(v)
		end

		return v
	end)
end

local function getOperationRootType(object, operationAST) -- 1 equivalent call inferred from this helper
	local operation = operationAST.operation
	if operation == "query" then
		return object:getQueryType()
	elseif operation == "mutation" then
		return object:getMutationType()
	elseif operation == "subscription" then
		return object:getSubscriptionType()
	end

	return nil
end

function visitRoot(data, operationAST, object, p, variables, p2, errors, p3)
	local operationRootType = getOperationRootType(object, operationAST) -- inferred equivalent call
	local fields = collectFields2(
		object,
		p,
		variables,
		operationRootType,
		operationAST.selectionSet,
		Map.new(),
		Set.new()
	)
	return visitObjectValue(
		data,
		operationRootType,
		fields,
		object,
		p,
		variables,
		p2,
		1,
		errors,
		p3
	)
end

function visitObjectValue(node, kind, fields, object, p, p2, byName, p3: number, items, p4)
	local typeFields = kind:getFields()

	local v = if typeof(byName) == "table" then byName[kind.name] else nil

	local __enter = if typeof(v) == "table" then v.__enter else nil

	local v2 = if __enter ~= nil then __enter(node) else node

	local errorMap
	if items ~= nil then
		local sortedErrors = sortErrorsByPathSegment(items, p3)
		errorMap = sortedErrors.errorMap
		for _, unpathedError in sortedErrors.unpathedErrors do
			p4.unpathedErrors:add(unpathedError)
		end
	end
	for _, list in fields do
		local v3, v4 = table.unpack(list, 1, 2)

		local value = v4[1].name.value

		local kind2
		if typeof(typeFields:get(value)) == "table" then
			kind2 = typeFields:get(value).type
		end

		if kind2 == nil then
			if value == "__typename" then
				kind2 = TypeNameMetaFieldDef.type
			elseif value == "__schema" then
				kind2 = SchemaMetaFieldDef.type
			end
		end

		local pathIndex = p3 + 1
		local err

		if errorMap then
			err = errorMap[tostring(v3)]
			if err ~= nil then
				errorMap[tostring(v3)] = nil
			end

			addPathSegmentInfo(kind, value, pathIndex, err, p4)
		end
		local result = visitFieldValue(
			node[tostring(v3)],
			kind2,
			v4,
			object,
			p,
			p2,
			byName,
			pathIndex,
			err,
			p4
		)

		updateObject(v2, v3, result, v, value)
	end

	local __typename = v2.__typename
	if __typename ~= nil then
		updateObject(v2, "__typename", __typename, v, "__typename")
	end

	if errorMap then
		for k in errorMap do
			local err = errorMap[k]

			for _, v3 in err do
				p4.unpathedErrors:add(v3)
			end
		end
	end

	local __leave = if typeof(v) == "table" then v.__leave else nil

	if __leave ~= nil then
		return (__leave(v2))
	end
	return v2
end

function updateObject(dict, p: string, p2, dict2, key: string)
	if dict2 == nil then
		dict[tostring(p)] = p2
		return
	end

	local fn = dict2[key]

	if fn == nil then
		dict[tostring(p)] = p2
		return
	end
	local result = fn(p2)
	if result == nil then
		dict[tostring(p)] = nil
		return
	end
	dict[tostring(p)] = result
end
local function visitListValue(node, ofType, p, object, p2, p3, p4, p5: number, p6, p7)
	return Array.map(node, function(p8)
		return visitFieldValue(
			p8,
			ofType,
			p,
			object,
			p2,
			p3,
			p4,
			p5 + 1,
			p6,
			p7
		)
	end)
end

function visitFieldValue(node, kind, p, object, p2, p3, byName, p4: number, p5, p6)
	local items = if p5 ~= nil then p5 else {}

	if node == nil or node == NULL then
		return node
	end

	local nullableType = getNullableType(kind)
	if Boolean.toJSBoolean(isListType(nullableType)) then
		return visitListValue(
			node,
			nullableType.ofType,
			p,
			object,
			p2,
			p3,
			byName,
			p4,
			items,
			p6
		)
	end
	if Boolean.toJSBoolean(isAbstractType(nullableType)) then
		local kind2 = object:getType(node.__typename)
		local subFields = collectSubFields(object, p2, p3, kind2, p)
		return visitObjectValue(
			node,
			kind2,
			subFields,
			object,
			p2,
			p3,
			byName,
			p4,
			items,
			p6
		)
	end
	if Boolean.toJSBoolean(isObjectType(nullableType)) then
		local subFields = collectSubFields(object, p2, p3, nullableType, p)
		return visitObjectValue(
			node,
			nullableType,
			subFields,
			object,
			p2,
			p3,
			byName,
			p4,
			items,
			p6
		)
	end
	local fn = if typeof(byName) == "table" then byName[nullableType.name] else nil

	if fn == nil then
		return node
	end

	local result = fn(node)

	return if result == nil then node else result
end

function sortErrorsByPathSegment(path, key: number)
	local errorMap = {}

	local set = Set.new()
	for _, item in path do
		local v = if typeof(item.path) == "table" then item.path[key] else nil
		if v == nil then
			set:add(item)
		elseif Array.indexOf(Object.keys(errorMap), tostring(v)) ~= -1 then
			table.insert(errorMap[tostring(v)], item)
		else
			errorMap[tostring(v)] = { item }
		end
	end
	return { errorMap = errorMap, unpathedErrors = set }
end

function addPathSegmentInfo(kind, fieldName: string, pathIndex: number, err, p)
	local err2 = if err ~= nil then err else {}
	for _, v in err2 do
		local v2 = { type = kind, fieldName = fieldName, pathIndex = pathIndex }
		local list = p.segmentInfoMap:get(v)
		if list == nil then
			p.segmentInfoMap:set(v, { v2 })
		else
			table.insert(list, v2)
		end
	end
end
return VisitResult