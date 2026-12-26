local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local SharedFlags = require(parent.SharedFlags)
local FIntFriendsChatModeratedMaskMinLength = SharedFlags.FIntFriendsChatModeratedMaskMinLength
local FIntFriendsChatModeratedMaskMaxLength = SharedFlags.FIntFriendsChatModeratedMaskMaxLength

local function getModeratedMaskText(text: string): string
	local v = FIntFriendsChatModeratedMaskMaxLength - FIntFriendsChatModeratedMaskMinLength + 1

	return string.rep("#", FIntFriendsChatModeratedMaskMinLength + string.byte(text, #text) % v)
end

return getModeratedMaskText