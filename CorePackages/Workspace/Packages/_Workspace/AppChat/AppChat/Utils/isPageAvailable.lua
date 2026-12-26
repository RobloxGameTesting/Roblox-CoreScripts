local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local EnumScreens = require(AppChat.EnumScreens)
local ChatPlacementContext = require(AppChat.Contexts.ChatPlacementContext)
local isPlacementInExperience = ChatPlacementContext.isPlacementInExperience
local SharedFlags = require(parent.SharedFlags)
local FFlagAppChatOnConsoles = SharedFlags.FFlagAppChatOnConsoles
local FFlagAppChatHidePrivacySettingsWithoutWebView = require(AppChat.Flags.FFlagAppChatHidePrivacySettingsWithoutWebView)

local set = {
	[EnumScreens.AddFriends] = true,
	[EnumScreens.PrivacySettings] = true,
	[EnumScreens.GameDetail] = true,
	[EnumScreens.ViewUserProfile] = true,
	[EnumScreens.Groups] = true,
}

local dict = {
	[EnumScreens.Groups] = true,
	[EnumScreens.PrivacySettings] = FFlagAppChatHidePrivacySettingsWithoutWebView,
}

return function(key: string, p, flag: boolean?): boolean
	if isPlacementInExperience(p) and set[key] then
		return false
	end

	if FFlagAppChatOnConsoles and flag == false and dict[key] then
		return false
	end

	return true
end