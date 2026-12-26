-- 4 of 4 functions are the same as in GraphQL 15.6.3 (Roblox/graphql-lua, MIT) and take their names from there

local HttpService = game:GetService("HttpService")

local function replaceLeadingQuote(str) -- 1 equivalent call inferred from this helper
	str = string.gsub(str, '\n"', "\n`")
	if str.sub(str, 1, 1) == '"' then
		return "`" .. string.sub(str, 2)
	end
	return str
end

local function replaceTrailingQuote(str) -- 1 equivalent call inferred from this helper
	str = string.gsub(str, '"\n', "`\n")
	if str.sub(str, -1) == '"' then
		return string.sub(str, 1, -2) .. "`"
	end
	return str
end

local function inspectStr(str: string)
	if str == nil then
		return "nil"
	end
	str = HttpService:JSONEncode(str)
	str = replaceTrailingQuote(replaceLeadingQuote(str)) -- inferred equivalent call
	str = string.gsub(str, '\\"', '"')
	str = string.gsub(str, "\\\\", "\\")
	return str
end

return { inspectStr = inspectStr }