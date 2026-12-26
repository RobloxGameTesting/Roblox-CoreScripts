local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent
local Roact = require(parent.Roact)
local Dictionary = require(parent.llama).Dictionary
local ExpChatShared = require(parent.ExpChatShared)
local FFlagExpChatEnableV2ChatWindow = require(ExpChat.Flags.FFlagExpChatEnableV2ChatWindow)
local GetFFlagTextChatEnableUniverseChatTabs = ExpChatShared.Flags.GetFFlagTextChatEnableUniverseChatTabs

local BottomLockedScrollViewV3 = require(ExpChat.ChatWindow.UI.BottomLockedScrollViewV3)

local ScrollingView = Roact.PureComponent:extend("ScrollingView")
ScrollingView.defaultProps = {}

function ScrollingView:render()
	local v = {}
	if FFlagExpChatEnableV2ChatWindow then
		v = {
			showTranslationButton = self.props.showTranslationButton,
			chatWindowSettings = self.props.chatWindowSettings,
			textTransparency = self.props.textTransparency,
			onTextMessageLabelButtonActivated = self.props.onTextMessageLabelButtonActivated,
			isSpatialUIEnabled = self.props.isSpatialUIEnabled,
			chatWindowTransparencyBindable = self.props.chatWindowTransparencyBindable,
			visible = self.props.visible,
			selectedChannelName =
				if GetFFlagTextChatEnableUniverseChatTabs() then self.props.selectedChannelName else nil,

			historicalMessageCountSignal = self.props.historicalMessageCountSignal,
		}
	end
	v.messageComponentsSignal = self.props.messageComponentsSignal
	return Roact.createElement("ImageButton", {
		BackgroundTransparency = 1,
		Selectable = false,
		Size = self.props.size,
	}, {
		bottomLockedScrollView = Roact.createElement(
			BottomLockedScrollViewV3,
			Dictionary.join({
				Size = UDim2.fromScale(1, 1),
				isChannelBarVisible = self.props.isChannelBarVisible,
				scrollResetKey = self.props.scrollResetKey,
				scrollToTopOnReset = self.props.scrollToTopOnReset,
				onCanvasPositionChanged = self.props.onCanvasPositionChanged,
				contentTopPadding = self.props.contentTopPadding,
			}, v)
		),
	})
end

return ScrollingView