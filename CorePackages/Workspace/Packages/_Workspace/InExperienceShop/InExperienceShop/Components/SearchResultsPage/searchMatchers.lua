local InExperienceShop = script:FindFirstAncestor("InExperienceShop")

local Types = require(InExperienceShop.Types)

local function tokenize(text: string) -- 2 equivalent calls inferred from this helper
	local result = {}
	for match in string.gmatch(text, "%S+") do
		table.insert(result, match)
	end
	return result
end

local function trim(text: string) -- 1 equivalent call inferred from this helper
	return string.match(text, "^%s*(.-)%s*$") or ""
end

local function startsWith(text: string, pattern: string): boolean -- 1 equivalent call inferred from this helper
	if #pattern > #text then
		return false
	end
	return string.sub(text, 1, #pattern) == pattern
end

local function anyWordEquals(items, pattern: string): boolean -- 1 equivalent call inferred from this helper
	for _, item in items do
		if item == pattern then
			return true
		end
	end
	return false
end

local function anyWordStartsWith(items, pattern: string): boolean -- 1 equivalent call inferred from this helper
	for _, item in items do
		if startsWith(item, pattern) then -- inferred equivalent call
			return true
		end
	end
	return false
end

local function anyWordIncludes(texts, pattern: string): boolean
	for _, text in texts do
		if string.find(text, pattern, 1, true) ~= nil then
			return true
		end
	end
	return false
end

local function maxEditsFor(len: number): number -- 2 equivalent calls inferred from this helper
	if len >= 8 then
		return 2
	end
	return 1
end

local function editDistanceWithin(pattern: string, text: string, p: number): boolean
	if pattern == text then
		return true
	end
	local maxMinMaxValue = #pattern
	local minMaxValue = #text
	if math.abs(maxMinMaxValue - minMaxValue) > p then
		return false
	end
	if maxMinMaxValue < minMaxValue then
		pattern, text = text, pattern
		maxMinMaxValue, minMaxValue = minMaxValue, maxMinMaxValue
	end
	if minMaxValue == 0 then
		return maxMinMaxValue <= p
	end

	local v = table.create(minMaxValue + 1)
	local v2 = table.create(minMaxValue + 1)
	local v3 = table.create(minMaxValue + 1)
	for i = 0, minMaxValue do
		v2[i + 1] = i
	end
	for i = 1, maxMinMaxValue do
		v3[1] = i
		local currentIndex = i
		local byte = string.byte(pattern, i)

		local byte2 = if i >= 2 then string.byte(pattern, i - 1) else 0
		for j = 1, minMaxValue do
			local byte3 = string.byte(text, j)
			local v4 = if byte == byte3 then 0 else 1
			local v5 = v2[j + 1] + 1
			local v6 = v3[j] + 1
			local sum = v2[j] + v4
			local v7 = v5
			if v7 > v6 then
				v7 = v6
			end
			if v7 > sum then
				v7 = sum
			end

			if i >= 2 and j >= 2 and byte == string.byte(text, j - 1) and byte2 == byte3 then
				local v8 = v[j - 1] + 1
				if v7 > v8 then
					v7 = v8
				end
			end
			v3[j + 1] = v7
			if v7 < currentIndex then
				currentIndex = v7
			end
		end
		if currentIndex > p then
			return false
		end

		v, v2, v3 = v2, v3, v
	end
	return v2[minMaxValue + 1] <= p
end

local function anyWordWithinEditDistance(items, pattern: string, p: number): boolean -- 1 equivalent call inferred from this helper
	for _, item in items do
		if editDistanceWithin(pattern, item, p) then
			return true
		end
	end
	return false
end

local function anyWordHasFuzzyPrefix(texts, pattern: string, p: number): boolean
	local len = #pattern
	for _, text in texts do
		if len <= #text and editDistanceWithin(pattern, string.sub(text, 1, len), p) then
			return true
		end
	end
	return false
end

local function substringMatch(items, text: string, p: number)
	if p <= 0 then
		return {}
	end
	if text == "" then
		return {}
	end
	local pattern = string.lower(text)
	local result = {}
	for _, item in items do
		if string.find(string.lower(item.name), pattern, 1, true) ~= nil then
			table.insert(result, item)
			if p <= #result then
				break
			end
		end
	end
	return result
end

local function scoreToken(name: string, items, pattern: string, len: number): number
	if name == pattern then
		return 100
	elseif anyWordEquals(items, pattern) then -- inferred equivalent call
		return 50
	elseif anyWordStartsWith(items, pattern) then -- inferred equivalent call
		return 20
	end

	if #pattern >= 5 and anyWordHasFuzzyPrefix(items, pattern, maxEditsFor(#pattern)) then -- inferred equivalent call
		return 8
	end
	if #pattern > 1 and string.find(name, pattern, 1, true) ~= nil then
		return 5
	end
	if #pattern == 1 and len > 1 and anyWordIncludes(items, pattern) then
		return 5
	end

	if #pattern >= 4 and anyWordWithinEditDistance(items, pattern, maxEditsFor(#pattern)) then -- inferred equivalent call
		return 12
	end
	return 0
end

local function fuzzyMatch(items, text: string, p: number)
	if p <= 0 then
		return {}
	end

	local text2 = string.lower(trim(text)) -- inferred equivalent call
	if text2 == "" then
		return items
	end
	local result = tokenize(text2) -- inferred equivalent call
	local len = #result

	local list = {}
	for index, item in items do
		local name = string.lower(item.name)
		local result2 = tokenize(name) -- inferred equivalent call
		local score = 0
		local found = false
		for _, pattern in result do
			local scoreToken2 = scoreToken(name, result2, pattern, len)
			if scoreToken2 == 0 then
				found = true
				break
			end
			score += scoreToken2
		end
		if not found then
			table.insert(list, { item = item, score = score, index = index })
		end
	end

	table.sort(list, function(a, b): boolean
		if a.score ~= b.score then
			return a.score > b.score
		end
		return a.index < b.index
	end)

	local count = math.min(p, #list)
	local result2 = table.create(count)
	for i = 1, count do
		result2[i] = list[i].item
	end
	return result2
end

return {
	substringMatch = substringMatch,
	fuzzyMatch = fuzzyMatch,
}