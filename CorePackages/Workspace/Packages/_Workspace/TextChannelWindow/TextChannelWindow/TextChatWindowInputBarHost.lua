local GuiService = game:GetService("GuiService")

local Package = script.Parent.Parent
local React = require(Package.React)
local Foundation = require(Package.Foundation)
local ChatUIPrimitives = require(Package.ChatUIPrimitives)
local ExpressionCatalogResource = require(Package.ChatUIPrimitives.ExpressionCatalogResource)
local useLastInputMode = require(Package.FocusNavigationUtils).useLastInputMode
local TextChannelWindowAnalytics = require(script.Parent.TextChannelWindowAnalytics)
local useInExperienceLocalization = require(Package.ChatUIPrimitives).Hooks.useInExperienceLocalization
local Logger = require(script.Parent.Logger)
local Message = require(script.Parent.Message)
local MessageWriterContext = require(script.Parent.MessageWriterContext)
local runVirtualChatCommands = require(script.Parent.runVirtualChatCommands)
local useCanSendToChannel = require(script.Parent.useCanSendToChannel).useCanSendToChannel
local getFFlagExpChatProtectedChatInternalAPIs = require(Package.SharedFlags).getFFlagExpChatProtectedChatInternalAPIs
local sendTextToChannel = require(script.Parent.sendTextToChannel)
local getFFlagExpChatUseChatMuteStore = require(script.Parent.getFFlagExpChatUseChatMuteStore)
local FFlagExpChatComposerFigmaParity = require(Package.SharedFlags).FFlagExpChatComposerFigmaParity

local FFlagExpChatTextChannelWindowExpressionTray = require(script.Parent.Flags.FFlagExpChatTextChannelWindowExpressionTray)

local FFlagExpChatTextChannelWindowExpressionTrayEmoji = require(script.Parent.Flags.FFlagExpChatTextChannelWindowExpressionTrayEmoji)

local FFlagDebugExpChatTextChannelWindowStaticExpressions = require(script.Parent.Flags.FFlagDebugExpChatTextChannelWindowStaticExpressions)

local FFlagExpChatTextChannelWindowMessageComposer = require(script.Parent.Flags.FFlagExpChatTextChannelWindowMessageComposer)

local FFlagExpChatTCWRestoreSendSelectionGatedByInputMode = require(script.Parent.Flags.FFlagExpChatTCWRestoreSendSelectionGatedByInputMode)

local FFlagExpChatTextChannelWindowQuickWordsNonDirect = require(script.Parent.Flags.FFlagExpChatTextChannelWindowQuickWordsNonDirect)
local isDirectChatChannel = require(script.Parent.isDirectChatChannel)
local getDebugExpressionCatalog = require(script.Parent.TextChannelWindowExpressionTray.getDebugExpressionCatalog)
local sendExpression = require(script.Parent.TextChannelWindowExpressionTray.sendExpression)
local useTextChannelWindowComposerViewModel = require(script.Parent.useTextChannelWindowComposerViewModel)

local static = if FFlagDebugExpChatTextChannelWindowStaticExpressions
	then ExpressionCatalogResource.createStatic(getDebugExpressionCatalog())
	else nil

local ChatInputBarView = ChatUIPrimitives.ChatInputBarView
local MessageComposer = require(Package.ChatUIPrimitives.MessageComposer)
local useFocusInputBar = ChatUIPrimitives.Hooks.useFocusInputBar

local function TextChatWindowInputBarHost(props)
	local targetChannel = props.targetChannel
	local tokens = Foundation.Hooks.useTokens()
	local guiService = props.guiService or GuiService
	local focusNavEnabled = props.focusNavEnabled
	local textBoxRef = props.textBoxRef

	local lastInputMode = useLastInputMode()

	local canSendToChannel = useCanSendToChannel(props.targetChannel, props.localUserId)

	local inExperienceLocalization = useInExperienceLocalization()
	local result = React.useMemo(function()
		return {
			placeholder = inExperienceLocalization("CoreScripts.TextChat.InputBar.Hint.Touch"),
			disabled = inExperienceLocalization("CoreScripts.TextChat.InputBar.Hint.PrivacySettingsDisabled"),
			chatUnavailable = inExperienceLocalization("CoreScripts.TextChat.InputBar.Hint.ChatUnavailable"),
			readOnly = inExperienceLocalization("CoreScripts.TextChat.Error.ReadOnlyChannel"),
			presetDisclaimer = inExperienceLocalization("Feature.Chat.PresetChat.Disclaimer"),
		}
	end, { inExperienceLocalization })

	local messageWriter = MessageWriterContext.useMessageWriter()
	local name = if targetChannel then targetChannel.Name else nil

	local onSend = React.useCallback(
		function(kind: string)
			if not canSendToChannel then
				return
			end
			if targetChannel and kind ~= "" then
				if
					focusNavEnabled
					and (not FFlagExpChatTCWRestoreSendSelectionGatedByInputMode or lastInputMode == "Focus")
				then
					local current = if textBoxRef then textBoxRef.current else nil
					if current then
						guiService.SelectedCoreObject = current
					end
				end
				if getFFlagExpChatUseChatMuteStore() and props.localUserId then
					local result = runVirtualChatCommands(kind, props.localUserId)
					if result then
						if messageWriter then
							messageWriter.write(
								Message.createSystemMessage(
									inExperienceLocalization(
										result.key,
										if next(result.args) then result.args else nil
									)
								)
							)
						end
						return
					end
				end
				if FFlagExpChatTextChannelWindowExpressionTrayEmoji then
					task.spawn(sendTextToChannel, targetChannel, kind)
				else
					task.spawn(function()
						local success, result = pcall(function()
							if getFFlagExpChatProtectedChatInternalAPIs() then
								targetChannel:SendInternalAsync(kind)
							else
								targetChannel:SendAsync(kind)
							end
						end)
						if success then
							TextChannelWindowAnalytics.emit(TextChannelWindowAnalytics.Counters.Send, {
								result = "success",
								has_target = name ~= nil,
								target_text_channel_category = TextChannelWindowAnalytics.getChannelCategory(name),
							})
						else
							Logger:warning("SendAsync failed: {}", result)
							TextChannelWindowAnalytics.emit(TextChannelWindowAnalytics.Counters.Send, {
								result = "failure",
								has_target = name ~= nil,
								target_text_channel_category = TextChannelWindowAnalytics.getChannelCategory(name),
							})
						end
					end)
				end
			end
		end,
		{
			targetChannel,
			canSendToChannel,
			inExperienceLocalization,
			props.localUserId,
			messageWriter,
			name,
			focusNavEnabled,
			lastInputMode,
			textBoxRef,
			guiService,
		}
	)

	local v = props.canLocalUserChat == nil or props.canLocalUserChat
	local v2 = v and targetChannel ~= nil and canSendToChannel

	local v3
	if targetChannel == nil then
		v3 = result.chatUnavailable
	elseif not canSendToChannel then
		v3 = result.readOnly
	else
		v3 = result.disabled
	end

	local autocomplete = React.useMemo(function()
		return { commands = nil, emojis = true }
	end, {})

	local focusInputBar = useFocusInputBar(props.textBoxRef)
	local sendExpression2 = React.useCallback(function(p)
		return sendExpression(p, targetChannel, v)
	end, { targetChannel, v })

	local directChatChannel = FFlagExpChatTextChannelWindowQuickWordsNonDirect
		and not FFlagExpChatTextChannelWindowExpressionTrayEmoji
		and targetChannel ~= nil
		and isDirectChatChannel(targetChannel)
	local expressionTray

	if FFlagExpChatTextChannelWindowExpressionTray then
		expressionTray = {
			sendExpression = sendExpression2,
			canLocalUserChat = v,
			canSend = canSendToChannel and targetChannel ~= nil and not directChatChannel,
			onKeyboardActivated = focusInputBar.focus,
			footerText = result.presetDisclaimer,
			focusNavEnabled = focusNavEnabled == true,
			onOpenChanged = props.onExpressionTrayOpenChanged,
			catalogResource = static,
		}
	else
		expressionTray = nil
	end

	local expressionTray2
	if expressionTray then
		expressionTray2 = {
			catalogResource = expressionTray.catalogResource,
			onKeyboardActivated = expressionTray.onKeyboardActivated,
			canSend = expressionTray.canSend,
			onOpenChanged = expressionTray.onOpenChanged,
		}
	end

	local disabledOverlay
	if v3 and v3 ~= "" then
		disabledOverlay = React.createElement(Foundation.View, {
			tag = "size-full-0 auto-y",
			padding = {
				left = UDim.new(0, 16),
				right = UDim.new(0, 4),
				top = UDim.new(0, 10),
				bottom = UDim.new(0, 10),
			},
		}, {
			Text = React.createElement(Foundation.Text, {
				testId = "--social-exp-chat-text-input-disabled",
				tag = "size-full-0 auto-y text-body-medium text-align-x-left text-truncate-end content-muted",
				Text = v3,
			}),
		})
	end

	if FFlagExpChatTextChannelWindowMessageComposer then
		local textChannelWindowComposerViewModel = useTextChannelWindowComposerViewModel({
			canChat = v2,
			canChatFreely = v,
			targetChannel = targetChannel,
			disabledOverlay = disabledOverlay,
			onSend = onSend,
			expressionTray = expressionTray2,
			windowName = props.windowName,
			placeholderText = result.placeholder,
			textBoxRef = focusInputBar.ref,
			fontFace = props.fontFace,
		})
		return React.createElement(MessageComposer, textChannelWindowComposerViewModel)
	end

	return React.createElement(ChatInputBarView, {
		onSend = onSend,
		canLocalUserChat = v2,
		textSize = tokens.Typography.CaptionMedium.FontSize,
		fontFace = props.fontFace,
		placeholderText = result.placeholder,
		disabledChatPlaceholderText = v3,
		autocomplete = autocomplete,
		maximumCharacterLimit = 200,
		themedColors = true,
		textBoxRef = focusInputBar.ref,
		expressionTray = expressionTray,
		composerLayout = FFlagExpChatComposerFigmaParity,
		selectionImageObject = if focusNavEnabled then props.selectionCursor else nil,
	})
end

return React.memo(TextChatWindowInputBarHost)