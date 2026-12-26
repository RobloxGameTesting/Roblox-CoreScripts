local AppChat = script:FindFirstAncestor("AppChat")

local FFlagAppChatGetDeepValuePreserveFalse = require(AppChat.Flags.FFlagAppChatGetDeepValuePreserveFalse)
local getDeepValue2 = require(script.Parent.getDeepValue2)

if FFlagAppChatGetDeepValuePreserveFalse then
	return getDeepValue2
end

return function(p, text: string)
	local v = p
	for _, key in ipairs(text:split(".")) do
		if not v[key] then
			return nil
		end

		v = v[key]
	end

	return v
end