local set = {
	execute_luau = true,
	verify_luau = true,
}

local function cleanSummary(text): string? -- 2 equivalent calls inferred from this helper
	if typeof(text) ~= "string" then
		return nil
	end
	local text2 = string.match(text, "^%s*(.-)%s*$")
	if text2 == "" then
		return nil
	end

	return string.sub(text2, 1, (utf8.offset(text2, 121) or #text2 + 1) - 1)
end

local function getLeadingComment(code)
	if typeof(code) ~= "string" then
		return nil
	end
	for text in string.gmatch(code, "[^\r\n]+") do
		local text2 = string.match(text, "^%s*(.-)%s*$")
		if text2 ~= "" and string.sub(text2, 1, 3) ~= "--!" then
			if string.sub(text2, 1, 2) == "--" and string.match(text2, "^%-%-%[=*%[") == nil then
				return cleanSummary(string.match(text2, "^%-%-+%s*(.*)$")) -- inferred equivalent call
			end
			return nil
		end
	end
	return nil
end

local function getToolDisplaySummary(key: string?, p)
	if typeof(p) ~= "table" then
		return nil
	end
	local result = cleanSummary(p._display_summary) -- inferred equivalent call
	if result ~= nil then
		return result
	end
	if key ~= nil and set[key] then
		return getLeadingComment(p.code)
	end
	return nil
end

return { getToolDisplaySummary = getToolDisplaySummary }