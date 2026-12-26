local TextChatService = game:GetService("TextChatService")

local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent
local Roact = require(parent.Roact)
local RoactRodux = require(parent.RoactRodux)
local ExpChatShared = require(parent.ExpChatShared)

local Localization = require(script.Parent.Localization)
local GameLocalization = require(script.Parent.GameLocalization)
local AppContainer = require(script.Parent.AppContainer)
local createStore = require(script.Parent.createStore)

local GetPresetChatStore = require(ExpChat.Stores.GetPresetChatStore)
local Constants = require(ExpChat.PresetChat.Constants)
local FFlagExpChatPresetChatEnabled = ExpChatShared.Flags.FFlagExpChatPresetChatEnabled
local FFlagExpChatUniverseChatPresetEnabled = require(ExpChat.Flags.FFlagExpChatUniverseChatPresetEnabled)
local defineFastInt = game:DefineFastInt("ExpChatPresetChatLoadAnalyticsTimeoutMs", 20000)

local ExpChatEventReceiver = require(script.Parent.ExpChatEventReceiver)

local FriendsChatEventReceiverConnector = require(script.Parent.FriendsChatEventReceiverConnector)

local ShortcutNavReceiver = require(script.Parent.ShortcutNav.ShortcutNavReceiver)

local ExpChatPresetChatEmojiTabExperimentation = require(parent.SocialExperiments).ExpChatPresetChatEmojiTabExperimentation
local PresetChatEmojiTabExposureLogger = if ExpChatPresetChatEmojiTabExperimentation.isExperimentEnabled
	then require(script.Parent.PresetChat.PresetChatEmojiTabExposureLogger)
	else nil

local FFlagExpChatOpenChatWindowHasChatAccessExposure = require(ExpChat.Flags.FFlagExpChatOpenChatWindowHasChatAccessExposure)

local FFlagExpChatFriendsTabFewFriendsUserExposure = require(parent.SharedFlags).FFlagExpChatFriendsTabFewFriendsUserExposure
local OpenChatWindowHasChatAccessExposureLogger = require(script.Parent.OpenChatWindowHasChatAccessExposureLogger)

local getFFlagExpChatTelemetryEventTrigger = require(ExpChat.Flags.getFFlagExpChatTelemetryEventTrigger)

local function computePresetBitmap(allTextChannels)
	local presetChatStore = GetPresetChatStore(false)

	if not presetChatStore.getIsEnabled() or presetChatStore.getAccessLevel() ~= Constants.AccessLevel.Enabled then
		return 0
	end

	local v = 0
	for k in pairs(allTextChannels) do
		if k ~= "RBXSystem" then
			if k == "RBXGeneral" then
				v = bit32.bor(v, 1)
			else
				v = bit32.bor(v, 4)
			end
		end
	end

	if FFlagExpChatUniverseChatPresetEnabled and TextChatService:HasAllocatedUniverseChatContext("global") then
		v = bit32.bor(v, 2)
	end

	return v
end

local App = Roact.Component:extend("App")

local store = createStore()

App.defaultProps = {
	isChatWindowVisible = true,
	isChatInputBarVisible = true,
	isChannelBarVisible = false,
	isDefaultChatEnabled = true,
	isSpatialUIEnabled = false,

	store = store,
	translator = {
		FormatByKey = function(_, p): string
			return tostring(p)
		end,
	},
	gameTranslator = {
		TranslateGameText = function(_, _, p)
			return p
		end,
	},
}
function App:render()
	return self.props.isDefaultChatEnabled
		and Roact.createElement(RoactRodux.StoreProvider, { store = self.props.store }, {
			localization = Roact.createElement(Localization.Provider, {
				value = self.props.translator,
			}, {
				gameLocalization = Roact.createElement(
					GameLocalization.Provider,
					{ value = self.props.gameTranslator },
					{
						eventReceiver = Roact.createElement(ExpChatEventReceiver),
						friendsChatEventReceiver = Roact.createElement(FriendsChatEventReceiverConnector),
						shortcutNavReceiver = Roact.createElement(ShortcutNavReceiver),
						presetChatEmojiTabExposureLogger = if ExpChatPresetChatEmojiTabExperimentation.isExperimentEnabled
							then Roact.createElement(PresetChatEmojiTabExposureLogger)
							else nil,

						openChatWindowHasChatAccessExposureLogger = if FFlagExpChatOpenChatWindowHasChatAccessExposure or FFlagExpChatFriendsTabFewFriendsUserExposure
							then Roact.createElement(OpenChatWindowHasChatAccessExposureLogger)
							else nil,

						container = Roact.createElement(AppContainer, {
							isChatInputBarVisible = self.props.isChatInputBarVisible,
							isChatWindowVisible = self.props.isChatWindowVisible,
							isChannelBarVisible = self.props.isChannelBarVisible,
							getIconVoiceIndicator = self.props.getIconVoiceIndicator,
							onClickedVoiceIndicator = self.props.onClickedVoiceIndicator,
							onClickedCameraIndicator = self.props.onClickedCameraIndicator,
							selfViewListenerChanged = self.props.selfViewListenerChanged,
							getPermissions = self.props.getPermissions,
							displayCameraDeniedToast = self.props.displayCameraDeniedToast,
							isCamEnabledForUserAndPlace = self.props.isCamEnabledForUserAndPlace,
							isCameraOnlyUser = self.props.isCameraOnlyUser,
							isVoiceServiceInitialized = self.props.isVoiceServiceInitialized,
							isSpatialUIEnabled = self.props.isSpatialUIEnabled,
						}),
					}
				),
			}),
		})
end

if getFFlagExpChatTelemetryEventTrigger() then
	function App:didMount()
		local expChatLoadStartTime = self.props.expChatLoadStartTime
		if expChatLoadStartTime then
			if FFlagExpChatPresetChatEnabled then
				local elapsed = os.clock() - expChatLoadStartTime
				local presetChatStore = GetPresetChatStore(false)
				task.spawn(function()
					local startTime = os.clock()

					while presetChatStore.getIsLoading() and os.clock() - startTime < defineFastInt / 1000 do
						task.wait()
					end
					local state = self.props.store:getState()
					local allTextChannels = state.TextChannels and state.TextChannels.allTextChannels or {}
					TextChatService:SendExpChatLoadSuccess(elapsed, {
						preset_bitmap = computePresetBitmap(allTextChannels),
					})
				end)
			else
				TextChatService:SendExpChatLoadSuccess(os.clock() - expChatLoadStartTime)
			end
		end
	end
end

return App