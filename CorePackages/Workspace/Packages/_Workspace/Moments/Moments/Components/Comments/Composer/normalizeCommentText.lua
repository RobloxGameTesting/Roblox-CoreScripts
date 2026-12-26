local set = {
	[10] = true,
	[11] = true,
	[12] = true,
	[13] = true,
	[133] = true,
	[8232] = true,
	[8233] = true,
}

local set2 = {
	[9] = true,
	[32] = true,
	[160] = true,
	[5760] = true,
	[8192] = true,
	[8193] = true,
	[8194] = true,
	[8195] = true,
	[8196] = true,
	[8197] = true,
	[8198] = true,
	[8199] = true,
	[8200] = true,
	[8201] = true,
	[8202] = true,
	[8239] = true,
	[8287] = true,
	[12288] = true,
}

local set3 = {
	[6158] = true,
	[8203] = true,
	[8288] = true,
	[65279] = true,
}

local function normalizeAsciiWhitespace(text: string)
	local text2 = string.gsub(text, "%s+", function(text: string)
		return string.find(text, "[\n\11\f\r]") and "\n" or " "
	end)
	return (string.gsub(string.gsub(text2, "^[ \n]", ""), "[ \n]$", ""))
end

local function normalizeCommentText(text: string)
	if utf8.len(text) == nil then
		return normalizeAsciiWhitespace(text)
	end

	local list = {}
	local foundIndex
	local text2
	for i, key in utf8.codes(text) do
		local flag = set[key] == true
		local flag2 = set2[key] == true
		if flag or flag2 or set3[key] == true then
			if foundIndex ~= nil then
				table.insert(list, string.sub(text, foundIndex, i - 1))
				foundIndex = nil
			end
			if flag then
				text2 = "\n"
			elseif flag2 and text2 ~= "\n" then
				text2 = " "
			elseif text2 == nil then
				text2 = ""
			end
		elseif foundIndex == nil then
			if text2 ~= nil and #list > 0 then
				table.insert(list, text2)
			end
			text2 = nil
			foundIndex = i
		end
	end
	if foundIndex ~= nil then
		table.insert(list, string.sub(text, foundIndex))
	end
	return table.concat(list)
end

return normalizeCommentText