local Util = require(script.Parent:WaitForChild("Util"))

local ChatLocalization

pcall(function()
	ChatLocalization = require(game:GetService("Chat").ClientChatModules.ChatLocalization)
end)
if ChatLocalization == nil then
	ChatLocalization = { Get = function(self, _, text) return text end }
end

function ProcessMessage(text, object, p): boolean
	if string.sub(text, 1, 3):lower() ~= "/c " then
		return false
	end

	local replacement = string.sub(text, 4)

	local channel = object:GetChannel(replacement)
	if channel then
		object:SwitchCurrentChannel(replacement)
		if not p.ShowChannelsBar and object:GetCurrentChannel() then
			Util:SendSystemMessageToSelf(
				string.gsub(ChatLocalization:Get(
					"GameChat_SwitchChannel_NowInChannel",
					string.format("You are now chatting in channel: '%s'", replacement),
					{ RBX_NAME = replacement }
				), "{RBX_NAME}", replacement),
				channel,
				{}
			)
		end
	else
		local currentChannel = object:GetCurrentChannel()
		if currentChannel then
			Util:SendSystemMessageToSelf(
				string.gsub(ChatLocalization:Get(
					"GameChat_SwitchChannel_NotInChannel",
					string.format("You are not in channel: '%s'", replacement),
					{ RBX_NAME = replacement }
				), "{RBX_NAME}", replacement),
				currentChannel,
				{ ChatColor = Color3.fromRGB(245, 50, 50) }
			)
		end
	end

	return true
end

return {
	[Util.KEY_COMMAND_PROCESSOR_TYPE] = Util.COMPLETED_MESSAGE_PROCESSOR,
	[Util.KEY_PROCESSOR_FUNCTION] = ProcessMessage,
}