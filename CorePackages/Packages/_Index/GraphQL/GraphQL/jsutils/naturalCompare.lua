-- 3 of 3 functions are the same as in GraphQL 15.6.3 (Roblox/graphql-lua, MIT) and take their names from there

local Packages = script.Parent.Parent.Parent
local LuauPolyfill = require(Packages.LuauPolyfill)
local Number = LuauPolyfill.Number
local String = LuauPolyfill.String
local isNaN = Number.isNaN
local isDigit, DIGIT_0

local function naturalCompare(aStr: string, bStr: string): number
	local aIdx = 1
	local bIdx = 1

	while aIdx <= #aStr and bIdx <= #bStr do
		local aChar = String.charCodeAt(aStr, aIdx)
		local bChar = String.charCodeAt(bStr, bIdx)

		if isDigit(aChar) and isDigit(bChar) then
			local aNum = 0
			repeat
				aIdx += 1
				aNum = aNum * 10 + aChar - DIGIT_0
				aChar = String.charCodeAt(aStr, aIdx)
			until not (isDigit(aChar) and aNum > 0)

			local bNum = 0
			repeat
				bIdx += 1
				bNum = bNum * 10 + bChar - DIGIT_0
				bChar = String.charCodeAt(bStr, bIdx)
			until not (isDigit(bChar) and bNum > 0)

			if aNum < bNum then
				return -1
			end

			if aNum > bNum then
				return 1
			end
		else
			if aChar < bChar then
				return -1
			end
			if aChar > bChar then
				return 1
			end
			aIdx += 1
			bIdx += 1
		end
	end

	return #aStr - #bStr
end

DIGIT_0 = 48
local DIGIT_9 = 57

isDigit = function(code: number): boolean
	return not isNaN(code) and code >= DIGIT_0 and code <= DIGIT_9
end

return { naturalCompare = naturalCompare }