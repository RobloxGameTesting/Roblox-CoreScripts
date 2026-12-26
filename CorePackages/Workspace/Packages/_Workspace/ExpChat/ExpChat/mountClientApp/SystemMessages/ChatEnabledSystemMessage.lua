local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent
local ExpChatShared = require(parent.ExpChatShared)

local displaySystemMessage = require(ExpChat.displaySystemMessage)

local FFlagExpChatUseUpdatedUserCountStrings = ExpChatShared.Flags.FFlagExpChatUseUpdatedUserCountStrings
local text = FFlagExpChatUseUpdatedUserCountStrings
	and "CoreScripts.TextChat.ChatWindow.ChatEnabled.ChatWithOnlinePlayers.BelowThreshold"
	or "CoreScripts.TextChat.ChatWindow.ChatEnabled.ChatWithOnlinePlayers.V3"

local function createDisplayChatEnabledMessage(data)
	local translator = data.translator
	local defaultSystemTextChannel = data.defaultSystemTextChannel
	local displayVirtualSystemMessage = data.displayVirtualSystemMessage

	return function()
		if displayVirtualSystemMessage then
			displayVirtualSystemMessage(text, nil, "👋 Say hi to everyone playing now!")
		else
			displaySystemMessage(
				text,
				nil,
				"Roblox.ChatEnabled.Info",
				translator,
				defaultSystemTextChannel,
				"👋 Say hi to everyone playing now!"
			)
		end
	end
end

return createDisplayChatEnabledMessage