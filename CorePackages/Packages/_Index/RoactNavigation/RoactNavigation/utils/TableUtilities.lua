-- 17 of 17 functions are the same as in RoactNavigation 0.5.10 (Roblox/roact-navigation, MIT) and take their names from there

local TableUtilities = {}
local defaultIgnore = {}

local function makeKeyString(key): string -- 2 equivalent calls inferred from this helper
	if type(key) == "string" then
		return string.format("%s", key)
	end
	return string.format("[%s]", tostring(key))
end

local function makeValueString(value): string
	local valueType = type(value)
	if valueType == "string" then
		return string.format("%q", value)
	elseif valueType == "function" or valueType == "table" then
		return string.format("<%s>", tostring(value))
	end
	return string.format("%s", tostring(value))
end

local function printKeypair(key, value, indentStr, comment) -- 1 equivalent call inferred from this helper
	local keyString = makeKeyString(key) -- inferred equivalent call
	local valueString = makeValueString(value)

	local commentStr = if comment then string.format(" -- %s", comment) else ""
	print(string.format("%s%s = %s,%s", indentStr, keyString, valueString, commentStr))
end

function TableUtilities.ShallowEqual(items, items2, ignore): boolean
	if not items or not items2 then
		return false
	elseif items == items2 then
		return true
	end

	if not ignore then
		ignore = defaultIgnore
	end

	for key, value in items do
		if items2[key] ~= value and not ignore[key] then
			return false
		end
	end
	for key, value in items2 do
		if items[key] ~= value and not ignore[key] then
			return false
		end
	end

	return true
end

local function formatDeepEqualMessage(message, level)
	if level ~= 0 then
		return message
	end

	return message:gsub("{1}", "first"):gsub("{2}", "second")
end

function TableUtilities.DeepEqual(items, value2, level)
	level = level or 0
	if items == value2 then
		return true
	end

	if typeof(items) ~= typeof(value2) then
		local message = ("{1} is of type %s, but {2} is of type %s"):format(typeof(items), typeof(value2))

		return false, formatDeepEqualMessage(message, level)
	end

	if typeof(items) == "table" then
		local visitedKeys = {}

		for key, value in items do
			visitedKeys[key] = true

			local success, innerMessage = TableUtilities.DeepEqual(value, value2[key], level + 1)
			if not success then
				local message = innerMessage:gsub("{1}", ("{1}[%s]"):format(tostring(key)))
					:gsub("{2}", ("{2}[%s]"):format(tostring(key)))

				return false, formatDeepEqualMessage(message, level)
			end
		end

		for key, value in value2 do
			if not visitedKeys[key] then
				local success, innerMessage = TableUtilities.DeepEqual(items[key], value, level + 1)

				if not success then
					local message = innerMessage:gsub("{1}", ("{1}[%s]"):format(tostring(key)))
						:gsub("{2}", ("{2}[%s]"):format(tostring(key)))

					return false, formatDeepEqualMessage(message, level)
				end
			end
		end

		return true
	end

	return false, formatDeepEqualMessage("{1} ~= {2}", level)
end

function TableUtilities.EqualKey(expected, key2, key: string?): boolean
	if expected and key2 and key and key ~= "" and expected[key] and key2[key] and expected[key] == key2[key] then
		return true
	end
	return false
end

function TableUtilities.TableDifference(items, dict)
	local new = {}

	for key, value in items do
		if dict[key] ~= items[key] then
			new[key] = value
		end
	end

	return new
end

local function membershipTable(list) -- 2 equivalent calls inferred from this helper
	local result = {}
	for i = 1, #list do
		result[list[i]] = true
	end
	return result
end

local function listOfKeys(items) -- 1 equivalent call inferred from this helper
	local result = {}
	for key, _ in items do
		table.insert(result, key)
	end
	return result
end

function TableUtilities.ListDifference(list, list2)
	return listOfKeys(TableUtilities.TableDifference(membershipTable(list), membershipTable(list2))) -- inferred equivalent call
end

function TableUtilities.CheckListConsistency(items)
	local containsNumberKey = false
	local containsStringKey = false
	local numberConsistency = true

	local index = 1
	for x, _ in items do
		if type(x) == "string" then
			containsStringKey = true
		elseif type(x) == "number" then
			if index ~= x then
				numberConsistency = false
			end
			containsNumberKey = true
		else
			return false
		end

		if containsStringKey and containsNumberKey then
			return false
		end

		index += 1
	end

	if containsNumberKey then
		return numberConsistency
	end

	return true
end

function TableUtilities.RecursiveToString(items, indent)
	indent = indent or ""

	if type(items) == "table" then
		local result = ""
		if not TableUtilities.CheckListConsistency(items) then
			result ..= "-- WARNING: this table fails the list consistency test\n"
		end
		result ..= "{\n"
		for k, item in items do
			if type(k) == "string" then
				result ..= "  " .. indent .. tostring(k) .. " = "
					.. TableUtilities.RecursiveToString(item, "  " .. indent) .. ";\n"
			end

			if type(k) == "number" then
				result ..= "  " .. indent .. TableUtilities.RecursiveToString(item, "  " .. indent) .. ",\n"
			end
		end
		return result .. indent .. "}"
	end

	return tostring(items)
end

function TableUtilities.Print(subTable2, indent)
	indent = indent or "  "

	if type(subTable2) ~= "table" then
		error("TableUtilities.Print must be passed a table", 2)
	end

	local printedTables = {}

	local function recurse(subTable, tableKey, level)
		printedTables[subTable] = true

		local indentStr = string.rep(indent, level)
		local valueIndentStr = string.rep(indent, level + 1)

		if tableKey then
			print(string.format("%s%s = %s {", indentStr, makeKeyString(tableKey), makeValueString(subTable))) -- inferred equivalent call
		else
			print(string.format("%s%s {", indentStr, makeValueString(subTable)))
		end

		for key, value in subTable do
			if type(value) == "table" then
				if printedTables[value] then
					printKeypair(key, value, valueIndentStr, "Possible cycle")
				else
					recurse(value, key, level + 1)
				end
			else
				printKeypair(key, value, valueIndentStr) -- inferred equivalent call
			end
		end

		print(string.format("%s}%s", indentStr, level > 0 and "," or ""))
	end

	recurse(subTable2, nil, 0)
end

function TableUtilities.FieldCount(items)
	local fieldCount = 0
	for _ in items do
		fieldCount += 1
	end
	return fieldCount
end

return TableUtilities