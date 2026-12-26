local function sortedKeys(items)
	local keys = {}
	for key in items do
		if type(key) == "string" then
			table.insert(keys, key)
		end
	end
	table.sort(keys)
	return keys
end

local function buildVariableEvaluations(flag: string, result)
	if type(result) == "boolean" then
		return { { flag = flag, result = result } }
	elseif type(result) == "string" or type(result) == "number" then
		local result2 = tostring(result)
		return {
			{ flag = flag, result = result2 },
			{ flag = flag .. ":" .. result2, result = true },
		}
	end

	return nil
end

local function buildIxpFeatureFlagsContext(object)
	local success, result = pcall(function()
		return object:GetRegisteredUserLayersToStatus()
	end)
	if not success or type(result) ~= "table" then
		return nil
	end

	local values = {}
	for _, v in sortedKeys(result) do
		if result[v] ~= Enum.IXPLoadingStatus.Initialized then
			continue
		end

		local success2, result2 = pcall(function()
			return object:GetUserLayerVariables(v)
		end)
		if not success2 or type(result2) ~= "table" then
			continue
		end

		for _, v2 in sortedKeys(result2) do
			local variableEvaluations = buildVariableEvaluations(string.format("ixp.%s.%s", v, v2), result2[v2])

			if variableEvaluations == nil or #values + #variableEvaluations > 100 then
				continue
			end
			table.move(variableEvaluations, 1, #variableEvaluations, #values + 1, values)
		end
	end

	if #values == 0 then
		return nil
	end

	return { values = values }
end

return buildIxpFeatureFlagsContext