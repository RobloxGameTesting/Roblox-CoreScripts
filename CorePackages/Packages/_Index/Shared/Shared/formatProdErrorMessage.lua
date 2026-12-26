-- 2 of 2 functions are the same as in Shared 17.3.14 (Roblox/react-luau, MIT) and take their names from there

local HttpService = game:GetService("HttpService")

local function formatProdErrorMessage(code, ...): string
	local url = "https://reactjs.org/docs/error-decoder.html?invariant=" .. tostring(code)
	local argsLength = select("#", ...)

	for i = 1, argsLength do
		url ..= "&args[]=" .. HttpService:UrlEncode(select(i, ...))
	end
	return string.format(
		"Minified React error #%d; visit %s for the full message or use the non-minified dev environment for full errors and additional helpful warnings.",
		code,
		url
	)
end

return formatProdErrorMessage