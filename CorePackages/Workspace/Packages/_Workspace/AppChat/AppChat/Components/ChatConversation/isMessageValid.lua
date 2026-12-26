local AppChat = script:FindFirstAncestor("AppChat")

local isOverLength = require(AppChat.Utils.isOverLength)
local FFlagAppChatUseGraphemeMessageLength = require(AppChat.Flags.FFlagAppChatUseGraphemeMessageLength)

return function(text, p): boolean
	if FFlagAppChatUseGraphemeMessageLength then
		if isOverLength(text, p, 300) then
			return false
		end
	elseif p < #text then
		return false
	end

	if text:match("^%s*$") then
		return false
	end

	return true
end