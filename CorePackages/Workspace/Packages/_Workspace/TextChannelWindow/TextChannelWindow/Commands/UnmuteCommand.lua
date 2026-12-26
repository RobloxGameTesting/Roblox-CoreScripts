local TextChannelWindow = script:FindFirstAncestor("TextChannelWindow")
local parent = TextChannelWindow.Parent

local ChatMute = require(parent.ChatMute)

return {
	aliases = { "/unmute", "/um" },
	run = function(text: string, p: string)
		local entry = string.split(text, " ")[2]
		local unmuteTarget = ChatMute.resolveUnmuteTarget(entry, p)

		if unmuteTarget.playerInfo then
			ChatMute.unmutePlayer(unmuteTarget.playerInfo)
		end

		return { key = unmuteTarget.key, args = unmuteTarget.args }
	end,
}