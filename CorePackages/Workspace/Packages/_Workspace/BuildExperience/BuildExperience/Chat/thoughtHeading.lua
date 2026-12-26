local function getThoughtHeading(text): string?
	if typeof(text) ~= "string" then
		return nil
	end
	local text2 = string.match(text, "^%s*%*%*([^\r\n]-)%*%*")
	if text2 == nil then
		return nil
	end
	local text3 = string.match(text2, "^%s*(.-)%s*$")
	if text3 == "" then
		return nil
	end

	return string.sub(text3, 1, (utf8.offset(text3, 81) or #text3 + 1) - 1)
end

local list = {
	{ 192, 591 },
	{ 880, 1023 },
	{ 1024, 1327 },
	{ 1424, 1535 },
	{ 1536, 1791 },
	{ 3584, 3711 },
	{ 12352, 12543 },
	{ 13312, 19903 },
	{ 19968, 40959 },
	{ 44032, 55215 },
}

local function isWordCodepoint(p: number): boolean
	if p < 128 then
		return string.find(string.char(p), "[%w_]") ~= nil
	end

	if p == 215 or p == 247 then
		return false
	end
	for _, item in list do
		if p >= item[1] and p <= item[2] then
			return true
		end
	end
	return false
end

local function isWordBefore(text: string, start: number, flag: boolean)
	if start <= 1 then
		return false
	end
	if not flag then
		return string.find(string.sub(text, start - 1, start - 1), "[%w_]") ~= nil
	end
	local result = utf8.offset(text, -1, start)
	return result ~= nil and isWordCodepoint(utf8.codepoint(text, result))
end

local function isWordAt(text: string, x: number, flag: boolean) -- 1 equivalent call inferred from this helper
	if x > #text then
		return false
	end
	if not flag then
		return string.find(string.sub(text, x, x), "[%w_]") ~= nil
	end
	return isWordCodepoint(utf8.codepoint(text, x))
end

local function stripEmphasis(text: string, p: string): string
	local flag = utf8.len(text) ~= nil
	local pattern = `{p}+([^{p}%s][^{p}]-){p}+`
	local list = {}
	local v = 1
	while true do
		local start, finish, match = string.find(text, pattern, v)
		if start == nil or finish == nil or match == nil then
			break
		end
		if isWordBefore(text, start, flag) or isWordAt(text, finish + 1, flag) then -- inferred equivalent call
			table.insert(list, string.sub(text, v, start))
			v = start + 1
		else
			table.insert(list, string.sub(text, v, start - 1))
			table.insert(list, match)
			v = finish + 1
		end
	end
	table.insert(list, string.sub(text, v))
	return table.concat(list)
end

local function cleanThoughtBody(text: string)
	local text2 = string.gsub(text, "\r\n", "\n")

	local list = {}
	text2 = string.gsub(text2, "`([^`]+)`", function(p: string): string
		table.insert(list, p)
		return ("\1%*\2"):format(#list)
	end)
	text2 = string.gsub(text2, "%*%*", "")
	text2 = stripEmphasis(text2, "_")
	text2 = stripEmphasis(text2, "%*")
	text2 = string.gsub(text2, "\1(%d+)\2", function(p: string)
		return list[tonumber(p)]
	end)
	text2 = string.gsub(text2, "`", "")
	text2 = string.gsub(text2, "\n\n\n+", "\n\n")
	return (string.match(text2, "^%s*(.-)%s*$"))
end

local function splitThought(text: string)
	local match, match2 = string.match(text, "^%s*%*%*([^\r\n]-)%*%*(.*)$")
	local title = if match ~= nil then cleanThoughtBody(match) else ""
	if match2 == nil or title == "" then
		return { title = nil, body = cleanThoughtBody(text) }
	end
	return { title = title, body = cleanThoughtBody(match2) }
end

return {
	getThoughtHeading = getThoughtHeading,
	splitThought = splitThought,
}