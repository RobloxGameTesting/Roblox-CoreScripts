local TextChannelWindow = script:FindFirstAncestor("TextChannelWindow")
local parent = TextChannelWindow.Parent

local ChatMute = require(parent.ChatMute)

return {
	aliases = { "/mute", "/m" },
	run = function(text: string, p: string)
		local entry = string.split(text, " ")[2]
		local muteTarget = ChatMute.resolveMuteTarget(entry, p)

		if muteTarget.playerInfo then
			ChatMute.mutePlayer(muteTarget.playerInfo)
		end

		return { key = muteTarget.key, args = muteTarget.args }
	end,
}