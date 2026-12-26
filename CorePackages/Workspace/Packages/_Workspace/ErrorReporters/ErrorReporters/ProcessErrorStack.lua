local function splitStringWithMarks(value, list)
	if type(value) ~= "string" or type(list) ~= "table" then
		return value, ""
	end

	for _, item in ipairs(list) do
		local v, v2 = value.find(value, item, nil, true)

		if v ~= nil then
			local result = value.sub(value, 1, v - 1)
			local result2 = value.sub(value, v2 + 1)
			return result, result2
		end
	end

	return value, ""
end

local function findFileNameFromPath(text) -- 1 equivalent call inferred from this helper
	if type(text) ~= "string" then
		return ""
	end

	return string.match(text, "([^.]*)$")
end

local function ProcessErrorStack(text, p)
	local result = {}
	local sourceCodes = {}

	if not p then
		p = 0
	end

	if type(text) ~= "string" then
		return result, sourceCodes
	end

	for match in text:gmatch("[^\r\n]+") do
		local text2, value = splitStringWithMarks(match, { ", line ", ", Line ", ":" })
		local line, funcName = splitStringWithMarks(value, { " - " })

		if funcName == "" and line ~= "" then
			local match2, match3 = string.match(line, "^(%d+)%s*(.*)")
			if match2 then
				line = match2
				if match3 ~= "" then
					funcName = match3
				end
			end
		end

		if line ~= "" and text2 ~= "" then
			local _, _, match2 = string.find(text2, "Script '(.*)'")
			if match2 ~= nil then
				text2 = match2
			end

			local sourceCode = sourceCodes[text2]
			if sourceCode == nil then
				p += 1
				sourceCode = p
				sourceCodes[text2] = sourceCode
			end

			if funcName == "" then
				funcName = findFileNameFromPath(text2) -- inferred equivalent call
			end

			table.insert(result, {
				line = line,
				funcName = funcName,
				sourceCode = tostring(sourceCode),
			})
		end
	end

	local result2 = {}
	for path, sourceCode in pairs(sourceCodes) do
		result2[tostring(sourceCode)] = { path = path }
	end

	return result, result2, p
end

return ProcessErrorStack