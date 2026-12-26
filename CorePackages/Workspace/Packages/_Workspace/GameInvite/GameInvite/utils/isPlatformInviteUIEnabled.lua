local function isPlatformInviteUIEnabled()
	return game:GetEngineFeature("PlatformFriendsService")
		and game:GetService("PlatformFriendsService"):IsInviteFriendsEnabled()
end

return isPlatformInviteUIEnabled