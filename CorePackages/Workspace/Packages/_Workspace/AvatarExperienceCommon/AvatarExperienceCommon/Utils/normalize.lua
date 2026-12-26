local function normalizeType(value, p)
	if type(value) == p then
		return value
	end
	return nil, `Type {p} required, got {type(value)}.`
end

local function prepareValuesForError(items): string
	local texts = {}
	for _, item in items do
		table.insert(texts, tostring(item))
	end
	return table.concat(texts, ", ")
end

local function normalizeValue(p, list)
	if table.find(list, p) then
		return p
	end
	return nil, `Expected value to be one of {prepareValuesForError(list)}, got {p}.`
end

local function normalizeBoolean(value)
	return normalizeType(value, "boolean")
end

local function normalizeString(value)
	return normalizeType(value, "string")
end

local function normalizeNumber(value)
	return normalizeType(value, "number")
end

local function normalizeTable(dict, items)
	local texts = {}
	if type(dict) == "table" then
		local result = {}
		for k, item in items do
			local required = type(item) == "table" and item.required
			local fn = if type(item) == "table" then item.fn else item
			local entry = dict[k]

			if type(entry) == "nil" and not required then
				continue
			end

			local v, v2 = fn(entry)

			if v2 then
				table.insert(texts, `{k} normalization failed with: {v2}`)
			end

			if v2 and required then
				return nil, table.concat(texts, " ")
			end

			result[k] = v
		end
		local text
		if next(texts) then
			text = table.concat(texts, " ")
		end
		return result, text
	end
	return nil, `Type table required, got {type(dict)}.`
end

local function normalizeList(items, callback)
	if type(items) == "table" then
		local texts = {}
		local result = {}
		for k, item in items do
			local v, v2 = callback(item)
			if v2 then
				table.insert(texts, `{k} normalization failed with: {v2}`)
			end
			if v then
				table.insert(result, v)
			end
		end
		local text
		if next(texts) then
			text = table.concat(texts, " ")
		end
		return result, text
	end
	return nil, `Type table required, got {type(items)}.`
end

local function normalizeUnion(p, items)
	for _, item in items do
		local result = item(p)
		if result then
			return result
		end
	end
	return nil, "Value did not match any union."
end

local function normalizeStringToBoolean(value: string?)
	if value then
		return value == "true"
	end
	return nil, "value is nil"
end

local function makeNormalizeTableFn(items)
	return function(p)
		return normalizeTable(p, items)
	end
end

local function makeNormalizeListFn(callback)
	return function(items)
		return normalizeList(items, callback)
	end
end

local function makeNormalizeUnionFn(items)
	return function(p)
		return normalizeUnion(p, items)
	end
end

local function makeNormalizeValueFn(list)
	return function(p)
		return normalizeValue(p, list)
	end
end

local function makeRequired(fn)
	return { fn = fn, required = true }
end

local function normalizeNotEmptyString(value: string?)
	if value == nil or value == "" then
		return nil, nil
	end
	return normalizeString(value)
end

return {
	normalizeType = normalizeType,
	normalizeValue = normalizeValue,
	normalizeBoolean = normalizeBoolean,
	normalizeString = normalizeString,
	normalizeNumber = normalizeNumber,
	normalizeTable = normalizeTable,
	normalizeList = normalizeList,
	normalizeUnion = normalizeUnion,
	normalizeStringToBoolean = normalizeStringToBoolean,
	makeNormalizeTableFn = makeNormalizeTableFn,
	makeNormalizeListFn = makeNormalizeListFn,
	makeNormalizeUnionFn = makeNormalizeUnionFn,
	makeNormalizeValueFn = makeNormalizeValueFn,
	makeRequired = makeRequired,
	normalizeNotEmptyString = normalizeNotEmptyString,
}