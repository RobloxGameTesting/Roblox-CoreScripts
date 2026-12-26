local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent
local Set = require(parent.llama).Set

local getOtherDisplayNameInWhisperChannel = require(ExpChat.getOtherDisplayNameInWhisperChannel)

local v = {}

return function(p, p2)
	if p.TextChannel and string.find(p.TextChannel.Name, "^RBXWhisper") and not Set.has(v, p.TextChannel) then
		local otherDisplayNameInWhisperChannel = getOtherDisplayNameInWhisperChannel(p.TextChannel, p2)
		if otherDisplayNameInWhisperChannel then
			v = Set.add(v, p.TextChannel)
			return {
				key = "CoreScripts.TextChat.Notification.WhisperChat.Created",
				args = { RBX_NAME = otherDisplayNameInWhisperChannel },
				metadata = "Roblox.Whisper.Welcome.Sent",
			}
		end
	end

	return nil
end