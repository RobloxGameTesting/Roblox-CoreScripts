local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent

local React = require(parent.React)
local RoactUtils = require(parent.RoactUtils)
local SignalsReact = require(parent.SignalsReact)

local ExpChatPresetChatEmojiTabExperimentation = require(parent.SocialExperiments).ExpChatPresetChatEmojiTabExperimentation

local GetChatStatusStore = require(ExpChat.Stores.GetChatStatusStore)
local isUserChatEnabled = require(ExpChat.isUserChatEnabled)

local useSelector = RoactUtils.Hooks.RoactRodux.useSelector

local function selectIsChatWindowVisible(p)
	return p.ChatVisibility.isChatWindowEnabled.value
end

local function PresetChatEmojiTabExposureLogger()
	local result = useSelector(selectIsChatWindowVisible)
	local signalState = SignalsReact.useSignalState(GetChatStatusStore(false).getChatStatus)
	local userChatEnabled = isUserChatEnabled(signalState)

	React.useEffect(function()
		if result and userChatEnabled then
			ExpChatPresetChatEmojiTabExperimentation.logExposure()
		end
	end, { result, userChatEnabled })

	return nil
end

return PresetChatEmojiTabExposureLogger