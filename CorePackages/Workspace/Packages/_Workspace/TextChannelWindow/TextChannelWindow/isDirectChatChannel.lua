local SharedFlags = require(script:FindFirstAncestor("TextChannelWindow").Parent.SharedFlags)
local FFlagExpChatWhisperSetDirectChatRequester = SharedFlags.FFlagExpChatWhisperSetDirectChatRequester
local FFlagExpChatIgnoreWhisperNameForDirectChat = SharedFlags.FFlagExpChatIgnoreWhisperNameForDirectChat

local function isDirectChatChannel(p): boolean
	if
		(not FFlagExpChatWhisperSetDirectChatRequester or not FFlagExpChatIgnoreWhisperNameForDirectChat)
		and string.sub(p.Name, 1, 10) == "RBXWhisper"
	then
		return true
	end
	return p.DirectChatRequester ~= nil
end

return isDirectChatChannel