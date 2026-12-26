local Package = script.Parent.Parent

local React = require(Package.React)
local Foundation = require(Package.Foundation)
local Signals = require(Package.Signals)
local ChatUIPrimitives = require(Package.ChatUIPrimitives)
local TextChannelWindowAnalytics = require(script.Parent.TextChannelWindowAnalytics)
local useTranslationToggleAvailable = require(script.Parent.useTranslationToggleAvailable)
local useInExperienceLocalization = require(Package.ChatUIPrimitives).Hooks.useInExperienceLocalization

local FFlagTCWTranslationSupport = ChatUIPrimitives.Flags.FFlagTCWTranslationSupport
local FFlagExpChatTCWMessageList = require(script.Parent.Flags.FFlagExpChatTCWMessageList)
local FFlagExpChatMessageListFinishIntervals = ChatUIPrimitives.Flags.FFlagExpChatMessageListFinishIntervals
local FFlagExpChatMessageListInlineMetrics = ChatUIPrimitives.Flags.FFlagExpChatMessageListInlineMetrics

local MessageLayoutContainer = ChatUIPrimitives.MessageLayoutContainer

local MessageListContainer = if FFlagExpChatTCWMessageList and FFlagExpChatMessageListFinishIntervals
	then require(script.Parent.MessageListContainer)
	else nil

local function MessageListArea(props)
	local tokens = Foundation.Hooks.useTokens()
	local inExperienceLocalization = useInExperienceLocalization()

	local isTranslationSettingEnabled
	if FFlagTCWTranslationSupport then
		isTranslationSettingEnabled = useTranslationToggleAvailable()
	end

	local onScroll = React.useMemo(function()
		return TextChannelWindowAnalytics.createOnScrollCallback(props.windowName)
	end, { props.windowName })

	local contentPadding = React.useMemo(function()
		return {
			top = UDim.new(0, tokens.Size.Size_100),
			bottom = UDim.new(0, tokens.Size.Size_100),
			left = UDim.new(0, tokens.Size.Size_200),
			right = UDim.new(0, tokens.Size.Size_1400),
		}
	end, { tokens.Size.Size_100, tokens.Size.Size_200, tokens.Size.Size_1400 })

	if props.channelState == "no-channel" then
		return React.createElement(Foundation.Empty, {
			icon = { name = "icons/status/oof_xlarge" },
			text = inExperienceLocalization("CoreScripts.TextChat.Error.NoChannelSelected"),
		})
	elseif props.channelState == "not-member" then
		return React.createElement(Foundation.Empty, {
			icon = { name = "icons/status/oof_xlarge" },
			text = inExperienceLocalization("CoreScripts.TextChat.Error.NoChannelAccess"),
		})
	end
	if props.channelState ~= "member" then
		return React.createElement(Foundation.Empty, {
			icon = { name = "icons/status/oof_xlarge" },
			text = inExperienceLocalization("CoreScripts.TextChat.InputBar.Hint.ChatUnavailable"),
		})
	end

	if MessageListContainer then
		return React.createElement(MessageListContainer, {
			messagesSignal = props.messagesSignal,
			onScroll = onScroll,
			contentPadding = contentPadding,
			showAvatars = if FFlagExpChatMessageListInlineMetrics then props.showAvatars else nil,
		})
	end

	return React.createElement(MessageLayoutContainer, {
		messagesSignal = props.messagesSignal,
		layoutStyle = "textLine",
		fontFace = props.fontFace,
		Size = UDim2.fromScale(1, 1),
		contentPadding = contentPadding,
		onScroll = onScroll,
		selectableRows = props.selectableRows,
		selectionCursor = props.selectionCursor,
		isTranslationSettingEnabled = isTranslationSettingEnabled,
		onLatestUsernameChanged = props.onLatestUsernameChanged,
	})
end

return React.memo(MessageListArea)