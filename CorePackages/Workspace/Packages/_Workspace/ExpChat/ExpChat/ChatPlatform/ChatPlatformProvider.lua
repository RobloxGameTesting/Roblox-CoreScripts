local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent

local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)
local RoactUtils = require(parent.RoactUtils)
local SharedFlags = require(parent.SharedFlags)
local ChatUIPrimitives = require(parent.ChatUIPrimitives)

local Config = require(ExpChat.Config)
local ClientSettings = require(ExpChat.ClientSettings)
local ClientSettingsUtility = require(ExpChat.ClientSettings.ClientSettingsUtility)
local GetChatConfigurationStore = require(ExpChat.Stores.GetChatConfigurationStore)
local GetTransparencyStore = require(ExpChat.Stores.GetTransparencyStore)
local GetChatLayoutStore = require(ExpChat.Stores.GetChatLayoutStore)

local Provider = require(parent.ExpChatIntegration.ChatPlatformContext).Provider
local usePropSignal = ChatUIPrimitives.Hooks.usePropSignal
local useSelector = RoactUtils.Hooks.RoactRodux.useSelector
local FFlagExpChatUseChatConfigStore = SharedFlags.FFlagExpChatUseChatConfigStore
local FFlagFriendsChatSuggestedUsersXSmallRows = SharedFlags.FFlagFriendsChatSuggestedUsersXSmallRows

local chatWindowSettings = {
	ChatWindowBackgroundColor3 = Config.ChatWindowBackgroundColor3,
	ChatWindowBackgroundTransparency = Config.ChatWindowBackgroundTransparency,
	ChatWindowMaxWidth = Config.ChatWindowMaxWidth,
	ChatWindowMaxHeight = Config.ChatWindowMaxHeight,
}

local function makeInterpolators(clientSettings)
	return {
		getBackgroundColor = function(p)
			return ClientSettingsUtility.getBackgroundColor(p, clientSettings)
		end,
		getBackgroundTransparency = function(p)
			return ClientSettingsUtility.getBackgroundTransparency(p, clientSettings)
		end,
	}
end

local function ChatPlatformProvider(props)
	local clientSettings = React.useContext(ClientSettings)

	local v = if FFlagExpChatUseChatConfigStore
		then SignalsReact.useSignalState(GetChatConfigurationStore(false).getChatInputBarSettings)
		else useSelector(function(p)
			return p.ChatLayout.ChatInputBarSettings
		end)

	local interpolators = React.useMemo(function()
		return makeInterpolators(clientSettings)
	end, { clientSettings })

	local getChatInputBarSettings = usePropSignal(v)
	local getInterpolators = usePropSignal(interpolators)

	local value = React.useMemo(function()
		return {
			getChatWindowWidth =
				if FFlagFriendsChatSuggestedUsersXSmallRows then GetChatLayoutStore(false).getChatWindowWidth else nil,

			getChatInputBarSettings = getChatInputBarSettings,
			chatWindowSettings = chatWindowSettings,
			getInterpolators = getInterpolators,
			getTransparencyStore = GetTransparencyStore,
		}
	end, { getChatInputBarSettings, getInterpolators })

	return React.createElement(Provider, { value = value }, props.children)
end

return ChatPlatformProvider