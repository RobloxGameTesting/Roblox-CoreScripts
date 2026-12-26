local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local Cryo = require(parent.Cryo)
local getStandardSizeAvatarHeadShotRbxthumb = require(parent.UserLib).Utils.getStandardSizeAvatarHeadShotRbxthumb
local FFlagAppChatUseProfileFrameThumbnail = require(AppChat.Flags.FFlagAppChatUseProfileFrameThumbnail)

return function(p)
	return Cryo.List.map(p, function(p)
		return getStandardSizeAvatarHeadShotRbxthumb(tostring(p), FFlagAppChatUseProfileFrameThumbnail)
	end)
end