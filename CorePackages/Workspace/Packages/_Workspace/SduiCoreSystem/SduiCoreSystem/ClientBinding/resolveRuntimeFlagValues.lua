local text = game:DefineFastString("SduiRuntimeFlagNames", "")

local currentTexts
local count = 0

local function getNames()
	if currentTexts ~= nil then
		return currentTexts, count
	end

	local texts = {}
	local set = {}
	for _, text2 in string.split(text, ",") do
		local text3 = string.match(text2, "^%s*(.-)%s*$") or ""
		if text3 ~= "" and not set[text3] then
			if #texts >= 16 or #text3 > 128 or string.match(text3, "^[A-Za-z0-9_]+$") == nil then
				count += 1
			else
				set[text3] = true
				table.insert(texts, text3)
			end
		end
	end
	table.sort(texts)
	currentTexts = texts
	return texts, count
end

local function resolveRuntimeFlagValues(callback)
	local names, count = getNames()
	local result = {}
	local count2 = 0
	for _, name in names do
		local success, result2 = callback(name)
		if success and type(result2) == "boolean" then
			result[name] = result2
		else
			count2 += 1
		end
	end
	return result, count, count2
end

return resolveRuntimeFlagValues