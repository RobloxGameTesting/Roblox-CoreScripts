-- 25 of 26 functions are the same as in GraphQL 15.6.3 (Roblox/graphql-lua, MIT) and take their names from there; others: the main chunk

local Package = script.Parent.Parent.Parent
local parent = Package.Parent
local LuauPolyfill = require(parent.LuauPolyfill)
local Array = LuauPolyfill.Array
local Map = LuauPolyfill.Map
local Object = LuauPolyfill.Object

local NULL = require(Package.luaUtils.null)
local jsutils = Package.jsutils
local language = Package.language
local GraphQLError = require(Package.error.GraphQLError).GraphQLError
local inspect = require(jsutils.inspect).inspect
local Kind = require(language.kinds).Kind
local print_ = require(language.printer).print
local definition = require(Package.type.definition)
local getNamedType = definition.getNamedType
local isNonNullType = definition.isNonNullType
local isLeafType = definition.isLeafType
local isObjectType = definition.isObjectType
local isListType = definition.isListType
local isInterfaceType = definition.isInterfaceType
local typeFromAST = require(Package.utilities.typeFromAST).typeFromAST

local OverlappingFieldsCanBeMergedRule = {}

local findConflictsWithinSelectionSet
local collectConflictsBetweenFieldsAndFragment
local collectConflictsBetween
local collectConflictsWithin
local collectConflictsBetweenFragments
local getFieldsAndFragmentNames
local getReferencedFieldsAndFragmentNames
local findConflict
local sameArguments
local doTypesConflict
local subfieldConflicts
local PairSet

local function reasonMessage(reason) -- 1 equivalent call inferred from this helper
	if Array.isArray(reason) then
		return table.concat(
			Array.map(reason, function(item)
				local responseName, subReason = item[1], item[2]
				return ('subfields "%s" conflict because '):format(responseName) .. reasonMessage(subReason)
			end),
			" and "
		)
	end
	return reason
end

function OverlappingFieldsCanBeMergedRule.OverlappingFieldsCanBeMergedRule(context)
	local comparedFragmentPairs = PairSet.new()

	local cachedFieldsAndFragmentNames = {}

	return {
		SelectionSet = function(_self, selectionSet)
			local conflicts = findConflictsWithinSelectionSet(
				context,
				cachedFieldsAndFragmentNames,
				comparedFragmentPairs,
				context:getParentType(),
				selectionSet
			)
			for _, conflict in ipairs(conflicts) do
				local reasonInfo = conflict[1]
				local responseName = reasonInfo[1]
				local reason = reasonInfo[2]
				local fields1 = conflict[2]
				local fields2 = conflict[3]
				local reasonMsg = reasonMessage(reason) -- inferred equivalent call

				context:reportError(
					GraphQLError.new(
						('Fields "%s" conflict because %s. Use different aliases on the fields to fetch both if this was intentional.'):format(
							responseName,
							reasonMsg
						),
						Array.concat(fields1, fields2)
					)
				)
			end
		end,
	}
end

function findConflictsWithinSelectionSet(
	context,
	cachedFieldsAndFragmentNames,
	comparedFragmentPairs,
	parentType,
	selectionSet
)
	local conflicts = {}

	local fieldsAndFragment = getFieldsAndFragmentNames(
		context,
		cachedFieldsAndFragmentNames,
		parentType,
		selectionSet
	)
	local fieldMap, fragmentNames = fieldsAndFragment[1], fieldsAndFragment[2]

	collectConflictsWithin(
		context,
		conflicts,
		cachedFieldsAndFragmentNames,
		comparedFragmentPairs,
		fieldMap
	)

	if #fragmentNames ~= 0 then
		for i = 1, #fragmentNames do
			collectConflictsBetweenFieldsAndFragment(
				context,
				conflicts,
				cachedFieldsAndFragmentNames,
				comparedFragmentPairs,
				false,
				fieldMap,
				fragmentNames[i]
			)

			for j = i + 1, #fragmentNames do
				collectConflictsBetweenFragments(
					context,
					conflicts,
					cachedFieldsAndFragmentNames,
					comparedFragmentPairs,
					false,
					fragmentNames[i],
					fragmentNames[j]
				)
			end
		end
	end

	return conflicts
end

function collectConflictsBetweenFieldsAndFragment(
	context,
	conflicts,
	cachedFieldsAndFragmentNames,
	comparedFragmentPairs,
	areMutuallyExclusive,
	fieldMap,
	fragmentName
)
	local fragment = context:getFragment(fragmentName)
	if not fragment then
		return
	end

	local fieldsAndFragment = getReferencedFieldsAndFragmentNames(
		context,
		cachedFieldsAndFragmentNames,
		fragment
	)
	local fieldMap2, fragmentNames2 = fieldsAndFragment[1], fieldsAndFragment[2]

	if fieldMap == fieldMap2 then
		return
	end

	collectConflictsBetween(
		context,
		conflicts,
		cachedFieldsAndFragmentNames,
		comparedFragmentPairs,
		areMutuallyExclusive,
		fieldMap,
		fieldMap2
	)

	for i = 1, #fragmentNames2 do
		collectConflictsBetweenFieldsAndFragment(
			context,
			conflicts,
			cachedFieldsAndFragmentNames,
			comparedFragmentPairs,
			areMutuallyExclusive,
			fieldMap,
			fragmentNames2[i]
		)
	end
end

function collectConflictsBetweenFragments(
	context,
	conflicts,
	cachedFieldsAndFragmentNames,
	comparedFragmentPairs,
	areMutuallyExclusive,
	fragmentName1,
	fragmentName2
)
	if fragmentName1 == fragmentName2 then
		return
	end

	if comparedFragmentPairs:has(fragmentName1, fragmentName2, areMutuallyExclusive) then
		return
	end

	comparedFragmentPairs:add(fragmentName1, fragmentName2, areMutuallyExclusive)

	local fragment1 = context:getFragment(fragmentName1)
	local fragment2 = context:getFragment(fragmentName2)
	if not fragment1 or not fragment2 then
		return
	end

	local fieldAndFragment1 = getReferencedFieldsAndFragmentNames(
		context,
		cachedFieldsAndFragmentNames,
		fragment1
	)
	local fieldMap1, fragmentNames1 = fieldAndFragment1[1], fieldAndFragment1[2]

	local fieldAndFragment2 = getReferencedFieldsAndFragmentNames(
		context,
		cachedFieldsAndFragmentNames,
		fragment2
	)
	local fieldMap2, fragmentNames2 = fieldAndFragment2[1], fieldAndFragment2[2]

	collectConflictsBetween(
		context,
		conflicts,
		cachedFieldsAndFragmentNames,
		comparedFragmentPairs,
		areMutuallyExclusive,
		fieldMap1,
		fieldMap2
	)

	for j = 1, #fragmentNames2 do
		collectConflictsBetweenFragments(
			context,
			conflicts,
			cachedFieldsAndFragmentNames,
			comparedFragmentPairs,
			areMutuallyExclusive,
			fragmentName1,
			fragmentNames2[j]
		)
	end

	for i = 1, #fragmentNames1 do
		collectConflictsBetweenFragments(
			context,
			conflicts,
			cachedFieldsAndFragmentNames,
			comparedFragmentPairs,
			areMutuallyExclusive,
			fragmentNames1[i],
			fragmentName2
		)
	end
end

local function findConflictsBetweenSubSelectionSets(
	context,
	cachedFieldsAndFragmentNames,
	comparedFragmentPairs,
	areMutuallyExclusive,
	parentType1,
	selectionSet1,
	parentType2,
	selectionSet2
)
	local conflicts = {}

	local fieldAndFragment1 = getFieldsAndFragmentNames(
		context,
		cachedFieldsAndFragmentNames,
		parentType1,
		selectionSet1
	)
	local fieldMap1, fragmentNames1 = fieldAndFragment1[1], fieldAndFragment1[2]

	local fieldAndFragment2 = getFieldsAndFragmentNames(
		context,
		cachedFieldsAndFragmentNames,
		parentType2,
		selectionSet2
	)
	local fieldMap2, fragmentNames2 = fieldAndFragment2[1], fieldAndFragment2[2]

	collectConflictsBetween(
		context,
		conflicts,
		cachedFieldsAndFragmentNames,
		comparedFragmentPairs,
		areMutuallyExclusive,
		fieldMap1,
		fieldMap2
	)

	if #fragmentNames2 ~= 0 then
		for j = 1, #fragmentNames2 do
			collectConflictsBetweenFieldsAndFragment(
				context,
				conflicts,
				cachedFieldsAndFragmentNames,
				comparedFragmentPairs,
				areMutuallyExclusive,
				fieldMap1,
				fragmentNames2[j]
			)
		end
	end

	if #fragmentNames1 ~= 0 then
		for i = 1, #fragmentNames1 do
			collectConflictsBetweenFieldsAndFragment(
				context,
				conflicts,
				cachedFieldsAndFragmentNames,
				comparedFragmentPairs,
				areMutuallyExclusive,
				fieldMap2,
				fragmentNames1[i]
			)
		end
	end

	for i = 1, #fragmentNames1 do
		for j = 1, #fragmentNames2 do
			collectConflictsBetweenFragments(
				context,
				conflicts,
				cachedFieldsAndFragmentNames,
				comparedFragmentPairs,
				areMutuallyExclusive,
				fragmentNames1[i],
				fragmentNames2[j]
			)
		end
	end
	return conflicts
end

function collectConflictsWithin(context, conflicts, cachedFieldsAndFragmentNames, comparedFragmentPairs, fieldMap)
	for _, entry in fieldMap do
		local responseName = entry[1]
		local fields = entry[2]

		if #fields > 1 then
			for i = 1, #fields do
				for j = i + 1, #fields do
					local conflict = findConflict(
						context,
						cachedFieldsAndFragmentNames,
						comparedFragmentPairs,
						false,
						responseName,
						fields[i],
						fields[j]
					)
					if conflict then
						table.insert(conflicts, conflict)
					end
				end
			end
		end
	end
end

function collectConflictsBetween(
	context,
	conflicts,
	cachedFieldsAndFragmentNames,
	comparedFragmentPairs,
	parentFieldsAreMutuallyExclusive,
	fieldMap1,
	fieldMap2
)
	for _, responseName in ipairs(fieldMap1:keys()) do
		local fields2 = fieldMap2[responseName]
		if fields2 then
			local fields1 = fieldMap1[responseName]
			for i = 1, #fields1 do
				for j = 1, #fields2 do
					local conflict = findConflict(
						context,
						cachedFieldsAndFragmentNames,
						comparedFragmentPairs,
						parentFieldsAreMutuallyExclusive,
						responseName,
						fields1[i],
						fields2[j]
					)
					if conflict then
						table.insert(conflicts, conflict)
					end
				end
			end
		end
	end
end

function findConflict(
	context,
	cachedFieldsAndFragmentNames,
	comparedFragmentPairs,
	parentFieldsAreMutuallyExclusive: boolean,
	responseName: string,
	field1,
	field2
)
	local parentType1, node1, def1 = field1[1], field1[2], field1[3]
	local parentType2, node2, def2 = field2[1], field2[2], field2[3]

	local areMutuallyExclusive = parentFieldsAreMutuallyExclusive
		or parentType1 ~= parentType2 and isObjectType(parentType1) and isObjectType(parentType2)

	if not areMutuallyExclusive then
		local name1 = node1.name.value
		local name2 = node2.name.value
		if name1 ~= name2 then
			return {
				{ responseName, ('"%s" and "%s" are different fields'):format(name1, name2) },
				{ node1 },
				{ node2 },
			}
		end

		local args1 = node1.arguments or {}

		local args2 = node2.arguments or {}

		if not sameArguments(args1, args2) then
			return {
				{
					responseName,
					"they have differing arguments",
				},
				{ node1 },
				{ node2 },
			}
		end
	end

	local type1 = def1 and def1.type
	local type2 = def2 and def2.type

	if type1 and type2 and doTypesConflict(type1, type2) then
		return {
			{
				responseName,
				('they return conflicting types "%s" and "%s"'):format(
					inspect(type1),
					inspect(type2)
				),
			},
			{ node1 },
			{ node2 },
		}
	end

	local selectionSet1 = node1.selectionSet
	local selectionSet2 = node2.selectionSet
	if selectionSet1 and selectionSet2 then
		local conflicts = findConflictsBetweenSubSelectionSets(
			context,
			cachedFieldsAndFragmentNames,
			comparedFragmentPairs,
			areMutuallyExclusive,
			getNamedType(type1),
			selectionSet1,
			getNamedType(type2),
			selectionSet2
		)
		return subfieldConflicts(conflicts, responseName, node1, node2)
	end

	return nil
end

local sameValue
local _collectFieldsAndFragmentNames

function sameArguments(arguments1, arguments2)
	if #arguments1 ~= #arguments2 then
		return false
	end
	return Array.every(arguments1, function(argument1)
		local argument2 = Array.find(arguments2, function(p)
			return p.name.value == argument1.name.value
		end)
		if not argument2 then
			return false
		end
		return sameValue(argument1.value, argument2.value)
	end)
end

function sameValue(value1, value2): boolean
	return print_(value1) == print_(value2)
end

function doTypesConflict(type1, type2)
	if isListType(type1) then
		if isListType(type2) then
			return doTypesConflict(type1.ofType, type2.ofType)
		end
		return true
	end
	if isListType(type2) then
		return true
	end
	if isNonNullType(type1) then
		if isNonNullType(type2) then
			return doTypesConflict(type1.ofType, type2.ofType)
		end
		return true
	end
	if isNonNullType(type2) then
		return true
	end
	if isLeafType(type1) or isLeafType(type2) then
		return type1 ~= type2
	end
	return false
end

function getFieldsAndFragmentNames(context, cachedFieldsAndFragmentNames, parentType, selectionSet)
	local cached = cachedFieldsAndFragmentNames[selectionSet]
	if not cached then
		local nodeAndDefs = Map.new()
		local fragmentNames = {}
		_collectFieldsAndFragmentNames(
			context,
			parentType,
			selectionSet,
			nodeAndDefs,
			fragmentNames
		)
		cached = { nodeAndDefs, Object.keys(fragmentNames) }
		cachedFieldsAndFragmentNames[selectionSet] = cached
	end

	return cached
end

function getReferencedFieldsAndFragmentNames(context, cachedFieldsAndFragmentNames, fragment)
	local cached = cachedFieldsAndFragmentNames[fragment.selectionSet]
	if cached then
		return cached
	end

	local fragmentType = typeFromAST(context:getSchema(), fragment.typeCondition)
	return getFieldsAndFragmentNames(
		context,
		cachedFieldsAndFragmentNames,
		fragmentType,
		fragment.selectionSet
	)
end

function _collectFieldsAndFragmentNames(context, parentType, selectionSet, nodeAndDefs, fragmentNames)
	for _, selection in ipairs(selectionSet.selections) do
		local selectionKind = selection.kind
		if selectionKind == Kind.FIELD then
			local fieldName = selection.name.value
			local fieldDef
			if isObjectType(parentType) or isInterfaceType(parentType) then
				local fields = parentType:getFields()
				fieldDef = fields:get(fieldName)
			end
			local responseName = if selection.alias then selection.alias.value else fieldName
			if not nodeAndDefs[responseName] then
				nodeAndDefs[responseName] = {}
			end

			table.insert(nodeAndDefs[responseName], { parentType or NULL, selection or NULL, fieldDef or NULL })
		elseif selectionKind == Kind.FRAGMENT_SPREAD then
			fragmentNames[selection.name.value] = true
		elseif selectionKind == Kind.INLINE_FRAGMENT then
			local typeCondition = selection.typeCondition
			local inlineFragmentType = parentType
			if typeCondition then
				inlineFragmentType = typeFromAST(context:getSchema(), typeCondition)
			end
			_collectFieldsAndFragmentNames(
				context,
				inlineFragmentType,
				selection.selectionSet,
				nodeAndDefs,
				fragmentNames
			)
		end
	end
end

function subfieldConflicts(conflicts, responseName: string, node1, node2)
	if #conflicts > 0 then
		return {
			{
				responseName,
				Array.map(conflicts, function(conflict)
					return conflict[1]
				end),
			},
			Array.reduce(conflicts, function(allFields, fields)
				local fields1 = fields[2]
				return Array.concat(allFields, fields1)
			end, { node1 }),
			Array.reduce(conflicts, function(allFields, fields)
				local fields2 = fields[3]
				return Array.concat(allFields, fields2)
			end, { node2 }),
		}
	end

	return nil
end

PairSet = {}
local PairSetMetatable = { __index = PairSet }

function PairSet.new()
	local self = setmetatable({}, PairSetMetatable)
	self._data = {}
	return self
end

function PairSet:has(a: string, b: string, areMutuallyExclusive: boolean): boolean
	local first = self._data[a]
	local result = first and first[b]
	if result == nil then
		return false
	end

	if areMutuallyExclusive == false then
		return result == false
	end
	return true
end

function PairSet:add(a: string, b: string, areMutuallyExclusive: boolean)
	self:_pairSetAdd(a, b, areMutuallyExclusive)
	self:_pairSetAdd(b, a, areMutuallyExclusive)
end

function PairSet:_pairSetAdd(a: string, b: string, areMutuallyExclusive: boolean)
	local map = self._data[a]

	if not map then
		map = {}
		self._data[a] = map
	end

	map[b] = areMutuallyExclusive
end

return OverlappingFieldsCanBeMergedRule