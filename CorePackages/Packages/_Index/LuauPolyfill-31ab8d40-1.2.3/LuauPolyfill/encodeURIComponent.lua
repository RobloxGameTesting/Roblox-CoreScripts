-- 2 of 2 functions are the same as in LuauPolyfill 1.2.3 (Roblox/luau-polyfill, MIT) and take their names from there

local HttpService = game:GetService("HttpService")

local root = script.Parent
local Packages = root.Parent

local String = require(Packages.String)
local charCodeAt = String.charCodeAt
local Error = require(script.Parent.Error)

local function encodeURIComponent(value: string): string
	local valueLength = utf8.len(value)
	if valueLength == 0 or valueLength == nil then
		return ""
	end

	local check = charCodeAt(value, 1)
	if valueLength == 1 then
		if check == 55296 then
			error(Error.new("URI malformed"))
		end
		if check == 57343 then
			error(Error.new("URI malformed"))
		end
	end
	if check >= 56320 and check < 57343 then
		error(Error.new("URI malformed"))
	end
	local encoded = HttpService:UrlEncode(value)

	local result = encoded:gsub("%%2D", "-")
		:gsub("%%5F", "_")
		:gsub("%%2E", ".")
		:gsub("%%21", "!")
		:gsub("%%7E", "~")
		:gsub("%%2A", "*")
		:gsub("%%27", "'")
		:gsub("%%28", "(")
		:gsub("%%29", ")")
	return result
end

return encodeURIComponent