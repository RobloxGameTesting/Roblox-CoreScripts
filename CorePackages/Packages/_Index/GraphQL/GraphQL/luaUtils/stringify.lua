-- 2 of 2 functions are the same as in GraphQL 15.6.3 (Roblox/graphql-lua, MIT) and take their names from there

local HttpService = game:GetService("HttpService")
local NULL = require(script.Parent.null)
local encodedNull = HttpService:JSONEncode(NULL)

local function stringify(obj): string
	local encodedObj = HttpService:JSONEncode(obj)
	local nullReplacedString = encodedObj:gsub(encodedNull, "null")

	return nullReplacedString
end

return stringify