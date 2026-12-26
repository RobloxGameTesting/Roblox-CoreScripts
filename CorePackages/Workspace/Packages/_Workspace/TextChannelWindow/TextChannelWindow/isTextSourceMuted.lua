local TextChannelWindow = script:FindFirstAncestor("TextChannelWindow")
local parent = TextChannelWindow.Parent
local ChatMute = require(parent.ChatMute)

return function(player)
	local userId = tostring(player.UserId)
	if ChatMute.isUserIdMuted(userId) then
		return true
	end
	local player2 = game:GetService("Players"):GetPlayerByUserId(player.UserId)
	return player2 ~= nil
		and (ChatMute.isUsernameMuted(player2.Name) or ChatMute.isDisplayNameMuted(player2.DisplayName))
end