local ExpChatIntegration = script:FindFirstAncestor("ExpChatIntegration")
local parent = ExpChatIntegration.Parent

local Signals = require(parent.Signals)

local FFlagFriendsChatSuggestedUsersXSmallRows = require(parent.SharedFlags).FFlagFriendsChatSuggestedUsersXSmallRows

local ChatPlatformTypes = require(script.Parent.ChatPlatformTypes)
local createDefaultChatPlatformValue = require(script.Parent.createDefaultChatPlatformValue)

local function createMockChatPlatformValue(options)
	local options2 = options or {}
	local defaultChatPlatformValue = createDefaultChatPlatformValue()

	local getChatInputBarSettings = defaultChatPlatformValue.getChatInputBarSettings
	if options2.chatInputBarSettings ~= nil then
		getChatInputBarSettings = Signals.createSignal(options2.chatInputBarSettings)
	end

	local getInterpolators = defaultChatPlatformValue.getInterpolators
	if options2.interpolators ~= nil then
		getInterpolators = Signals.createSignal(options2.interpolators)
	end

	local getTransparencyStore = defaultChatPlatformValue.getTransparencyStore
	local transparencyStore = options2.transparencyStore
	if transparencyStore ~= nil then
		getTransparencyStore = function(_: boolean)
			return transparencyStore
		end
	end

	return {
		getChatWindowWidth = if FFlagFriendsChatSuggestedUsersXSmallRows
			then options2.getChatWindowWidth or defaultChatPlatformValue.getChatWindowWidth
			else nil,

		getChatInputBarSettings = getChatInputBarSettings,
		chatWindowSettings = options2.chatWindowSettings or defaultChatPlatformValue.chatWindowSettings,
		getInterpolators = getInterpolators,
		getTransparencyStore = getTransparencyStore,
	}
end

return createMockChatPlatformValue