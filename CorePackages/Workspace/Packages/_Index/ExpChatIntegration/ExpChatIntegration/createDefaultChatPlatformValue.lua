local ExpChatIntegration = script:FindFirstAncestor("ExpChatIntegration")
local parent = ExpChatIntegration.Parent

local Signals = require(parent.Signals)

local FFlagFriendsChatSuggestedUsersXSmallRows = require(parent.SharedFlags).FFlagFriendsChatSuggestedUsersXSmallRows

local ChatPlatformTypes = require(script.Parent.ChatPlatformTypes)

local chatWindowSettings = {
	ChatWindowBackgroundColor3 = Color3.fromRGB(34, 34, 34),
	ChatWindowBackgroundTransparency = 0.3,
	ChatWindowMaxWidth = 600,
	ChatWindowMaxHeight = 400,
}

local functions = {
	getBackgroundColor = function(guiObject)
		return guiObject.BackgroundColor3
	end,
	getBackgroundTransparency = function(guiObject)
		return guiObject.BackgroundTransparency
	end,
}

local transparencyStore = {
	setTextboxFocus = function() end,
	clearTextboxFocus = function() end,
	setDictationActive = function() end,
	clearDictationActive = function() end,
}

local function createDefaultChatPlatformValue()
	return {
		getChatWindowWidth = if FFlagFriendsChatSuggestedUsersXSmallRows then Signals.createSignal(nil) else nil,

		getChatInputBarSettings = Signals.createSignal({}),
		chatWindowSettings = chatWindowSettings,
		getInterpolators = Signals.createSignal(functions),
		getTransparencyStore = function(_: boolean)
			return transparencyStore
		end,
	}
end

return createDefaultChatPlatformValue