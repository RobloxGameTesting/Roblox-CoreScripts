local parent = script.Parent
local EngineFeatureEnableTextChannelDisplayMode = require(parent.Flags.EngineFeatureEnableTextChannelDisplayMode)

local TextChatService = game:GetService("TextChatService")

local function getTextChannelDisplayMode()
	if not EngineFeatureEnableTextChannelDisplayMode then
		return nil
	end

	local chatWindowConfiguration = TextChatService:FindFirstChildOfClass("ChatWindowConfiguration")
	if chatWindowConfiguration == nil then
		return nil
	end

	return chatWindowConfiguration.TextChannelDisplayMode
end

return getTextChannelDisplayMode