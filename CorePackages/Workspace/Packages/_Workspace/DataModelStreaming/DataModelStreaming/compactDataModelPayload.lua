local list = { "-inf", "-inf", "inf", "inf" }

local list2 = { 0, 0 }

local list3 = { 0, 0, 0, 0 }

local function roundToDecimalPrecision(value: number): number -- 1 equivalent call inferred from this helper
	if value >= 0 then
		return math.floor(value * 100_000 + 0.5) / 100_000
	end
	return math.ceil(value * 100_000 - 0.5) / 100_000
end

local function applyNumericPrecision(property)
	if typeof(property) == "number" then
		return roundToDecimalPrecision(property) -- inferred equivalent call
	elseif typeof(property) == "table" then
		local result = {}
		for k, value in property do
			result[k] = applyNumericPrecision(value)
		end
		return result
	end
	return property
end

local function toVectorCode(mapping): number?
	local len = #mapping

	if len ~= 2 and len ~= 4 then
		return nil
	end

	if len == 4 and mapping[1] == "-inf" and mapping[2] == "-inf" and mapping[3] == "inf" and mapping[4] == "inf" then
		return 0
	end

	for _, item in mapping do
		if typeof(item) ~= "number" or item ~= 0 then
			return nil
		end
	end

	return if len == 2 then 1 else 2
end

local function getSchemaName(p: string, property) -- 2 equivalent calls inferred from this helper
	local text = "s_"
	local typeName = typeof(property)
	if typeName == "boolean" then
		text = "b_"
	end
	if typeName == "number" then
		if property % 1 == 0 then
			text = "i_"
		else
			text = "n_"
		end
	end
	if typeName == "table" then
		text = "v_"
	end
	return text .. p
end

local function compressPackedProperties(items): string
	local foundKey = 0
	for k, item in items do
		if item ~= "" then
			foundKey = k
		end
	end

	if foundKey == 0 then
		return ""
	end

	local list = {}
	local lastValue = 1
	while foundKey >= lastValue do
		if items[lastValue] ~= "" then
			table.insert(list, items[lastValue])
			lastValue += 1
		else
			local v = lastValue
			while v <= foundKey and items[v] == "" do
				v += 1
			end
			local count = v - lastValue
			if count > 2 then
				table.insert(list, "-" .. tostring(count))
			else
				for _ = 1, count do
					table.insert(list, "")
				end
			end
			lastValue = v
		end
	end
	return table.concat(list, ",")
end

local function collectSchema(node)
	local schemaNameSet = {}

	local function collectProperties(node)
		for k, property in node.Properties do
			if property ~= nil then
				schemaNameSet[getSchemaName(k, property)] = true -- inferred equivalent call
			end
		end
		for _, child in node.Children do
			collectProperties(child)
		end
	end

	collectProperties(node)

	local keys = {}
	for key, _ in schemaNameSet do
		table.insert(keys, key)
	end
	table.sort(keys)

	local result = {}
	for k, key in keys do
		result[key] = k
	end

	return keys, result
end

local function compactDataModelPayload(node)
	local schema, result = collectSchema(node)

	local indicesBySerializedMappingValue = {}
	local mappings = {
		[0] = list,
		[1] = list2,
		[2] = list3,
	}
	local index = 3

	local function serializeMappingValue(mapping)
		local typeName = typeof(mapping)
		if typeName == "nil" then
			return "nil"
		elseif typeName == "boolean" then
			return mapping and "b:1" or "b:0"
		elseif typeName == "number" then
			return "n:" .. tostring(mapping)
		elseif typeName == "string" then
			return "s:" .. mapping
		elseif typeName == "table" then
			local count = #mapping
			local serializedMappingValues = table.create(count)
			for i = 1, count do
				serializedMappingValues[i] = serializeMappingValue(mapping[i])
			end

			local texts = {}
			for i, value in mapping do
				if typeof(i) ~= "number" or i < 1 or i > count or i % 1 ~= 0 then
					table.insert(texts, serializeMappingValue(i) .. "=" .. serializeMappingValue(value))
				end
			end
			table.sort(texts)
			return "t:[" .. table.concat(serializedMappingValues, ",") .. "]{" .. table.concat(texts, ",") .. "}"
		end
		return typeName .. ":" .. tostring(mapping)
	end

	local function mapValue(mapping)
		if typeof(mapping) == "table" then
			local vectorCode = toVectorCode(mapping)
			if vectorCode ~= nil then
				return vectorCode
			end
		end

		local serializedMappingValue = serializeMappingValue(mapping)
		local index2 = indicesBySerializedMappingValue[serializedMappingValue]
		if index2 ~= nil then
			return index2
		end

		while mappings[index] ~= nil do
			index += 1
		end

		local previousIndex = index
		index += 1
		indicesBySerializedMappingValue[serializedMappingValue] = previousIndex
		mappings[previousIndex] = mapping
		return previousIndex
	end

	local function encodeProperties(properties)
		local items = {}
		for i = 1, #schema do
			items[i] = ""
		end
		for k, property in properties do
			if property ~= nil then
				local schemaName = getSchemaName(k, property) -- inferred equivalent call
				local entry = result[schemaName]
				if entry ~= nil then
					items[entry] = tostring(mapValue(applyNumericPrecision(property)))
				end
			end
		end
		return compressPackedProperties(items)
	end

	local texts = {}
	local count = 1

	local function appendNode(child, parentId: number)
		local id = count
		count += 1

		local v = {
			id = id,
			parentId = parentId,
			p = encodeProperties(child.Properties),
		}
		local text = `{v.id},{v.parentId}`
		if v.p ~= "" then
			text ..= `,{v.p}`
		end
		table.insert(texts, text)

		for _, child2 in child.Children do
			appendNode(child2, id)
		end
	end

	local properties = encodeProperties(node.Properties)
	local text = "0,-1"
	if properties ~= "" then
		text ..= `,{properties}`
	end
	table.insert(texts, text)

	for _, child in node.Children do
		appendNode(child, 0)
	end

	return {
		mappings = mappings,
		root = table.concat(texts, "\n"),
		schema = schema,
	}
end

return compactDataModelPayload