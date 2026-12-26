-- 1 of 1 functions is the same as in ApolloClient 0.3.13 (Roblox/apollo-client-lua, MIT) and takes its names from there

local StringIndexOf = {}

function StringIndexOf.stringIndexOf(text: string, substring: string)
	local start = string.find(text, substring)

	if start == nil then
		return -1
	end
	return start
end

return StringIndexOf