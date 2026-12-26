local TabTypes = require(script.Parent.TabTypes)
local getOtherDisplayNameInWhisperChannel = require(script.Parent.getOtherDisplayNameInWhisperChannel)

local function getDisplayLabel(kind, text: string, p, p2, data)
	if kind == "TextChat" then
		if string.find(text, "RBXGeneral") then
			return data.yourServer
		elseif string.find(text, "RBXSystem") then
			return data.system
		elseif string.find(text, "^RBXTeam") then
			return data.team
		elseif string.find(text, "^RBXWhisper") and p and p2 then
			return getOtherDisplayNameInWhisperChannel(p, p2) or text
		end
	elseif kind == "UniverseChat" then
		if string.find(text, "RBXGlobal") then
			return data.moreServers
		end
	elseif kind == "FriendsChat" then
		return data.friends
	else
		TabTypes.unreachable(kind)
	end

	return text
end

return {
	LocalizationKeys = {
		yourServer = "CoreScripts.TextChat.ChannelTabs.Here",
		moreServers = "CoreScripts.TextChat.ChannelTabs.Global2",
		friends = "CoreScripts.TextChat.ChannelTabs.Friends",
		system = "CoreScripts.TextChat.ChannelTabs.System",
		team = "CoreScripts.TextChat.ChannelTabs.Team",
	},

	getDisplayLabel = getDisplayLabel,
}