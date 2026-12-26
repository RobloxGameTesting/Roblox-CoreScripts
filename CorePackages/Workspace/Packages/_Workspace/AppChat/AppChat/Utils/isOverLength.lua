local AppChat = script:FindFirstAncestor("AppChat")

local countChars = require(AppChat.Utils.countChars)
local countUtf16Units = require(AppChat.Utils.countUtf16Units)

local function isOverLength(p: string, p2: number, p3: number): boolean
	if #p <= math.min(p2, p3) then
		return false
	end
	return countUtf16Units(p) > p3 or countChars(p) > p2
end

return isOverLength