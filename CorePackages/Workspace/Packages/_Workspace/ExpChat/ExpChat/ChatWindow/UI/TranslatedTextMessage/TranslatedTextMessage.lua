local IXPService = game:GetService("IXPService")
local TextChatService = game:GetService("TextChatService")
local Players = game:GetService("Players")

local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent
local expChatParent = ExpChat.Parent
local UserProfiles = require(parent.UserProfiles)
local UserProfileStore = UserProfiles.Stores.UserProfileStore
local SignalsReact = require(parent.SignalsReact)
local React = require(expChatParent.React)
local RoactRodux = require(parent.RoactRodux)
local SharedFlags = require(parent.SharedFlags)
local DataHydration = require(parent.DataHydration)
local Signals = require(parent.Signals)
local Foundation = require(parent.Foundation)
local Dictionary = require(parent.llama).Dictionary
local Localization = require(ExpChat.Localization)

local isChatRegionLocked = require(ExpChat.isChatRegionLocked)
local showChatEnabledUI = require(ExpChat.showChatEnabledUI)

local GetMessagesStore = require(ExpChat.Stores.GetMessagesStore)
local GetChatStatusStore = require(ExpChat.Stores.GetChatStatusStore)
local GetChannelTabsStore = require(ExpChat.Stores.GetChannelTabsStore)

local UIBlox = require(parent.UIBlox)
local FFlagExpChatUseChannelTabsStore = SharedFlags.FFlagExpChatUseChannelTabsStore
local FFlagExpChatReportHistoricalRenders = SharedFlags.FFlagExpChatReportHistoricalRenders
local FFlagExpChatRenderHistoricalMessages = SharedFlags.FFlagExpChatRenderHistoricalMessages
local useStore = require(parent.RoactUtils).Hooks.RoactRodux.useStore
local shouldSendHighFrequencyTelemetry = require(ExpChat.shouldSendHighFrequencyTelemetry)
local expChatPerfTracker = require(parent.ChatUIPrimitives).Telemetry.ExpChatPerfTracker
local applyChatWindowMessageEffects = require(ExpChat.MessageEffects.applyChatWindowMessageEffects)
local getMessageEffects = require(ExpChat.MessageEffects.getMessageEffects)
local getChatWindowMessageEffects = require(ExpChat.MessageEffects.getChatWindowMessageEffects)
local getChatWindowPrefixOffset = require(ExpChat.MessageEffects.getChatWindowPrefixOffset)
local getChatWindowMessageLineHeight = require(ExpChat.MessageEffects.getChatWindowMessageLineHeight)
local MessageEffect = require(ExpChat.MessageEffects.MessageEffect)
local TextChatMessageChatActionType = require(ExpChat.TextChatMessageChatActionType)
local isChatWindowEnlargeEnabled = require(ExpChat.isChatWindowEnlargeEnabled)

local FFlagExpChatMessageEffectChatWindowEnlargePadding = require(ExpChat.Flags.FFlagExpChatMessageEffectChatWindowEnlargePadding)

local FFlagExpChatMessageEffectChatWindowEnlargeLineHeight = require(ExpChat.Flags.FFlagExpChatMessageEffectChatWindowEnlargeLineHeight)

local FIntExpChatMessageEffectChatWindowEnlargePaddingPixels = require(ExpChat.Flags.FIntExpChatMessageEffectChatWindowEnlargePaddingPixels)

local EngineFeatureTextChatReportEmojiTelemetryEnabled = require(ExpChat.Flags.EngineFeatureTextChatReportEmojiTelemetryEnabled)

local FFlagDebugMessageProfiling = require(ExpChat.Flags.FFlagDebugMessageProfiling)
local defineFastFlag = game:DefineFastFlag("ExpChatTranslationToggleSpacingFix", false)
local getFFlagExpChatUseUpdatedMessageRendered = require(ExpChat.Flags.getFFlagExpChatUseUpdatedMessageRendered)
local shouldReportMessageRender = require(ExpChat.shouldReportMessageRender)

local fIntExpChatMessageRenderUserThrottlePermyriad = require(ExpChat.Flags.getFIntExpChatMessageRenderUserThrottlePermyriad)()
local getFFlagExpChatExcludeFOMORenders = require(ExpChat.Flags.getFFlagExpChatExcludeFOMORenders)
local FFlagEnableInExpChatRewrite = require(ExpChat.Flags.FFlagEnableInExpChatRewrite)
local FStringInExpChatRewriteLabelKey = require(ExpChat.Flags.FStringInExpChatRewriteLabelKey)
local FStringInExpChatRewriteReasonKey = require(ExpChat.Flags.FStringInExpChatRewriteReasonKey)
local FFlagExpChatRewriteInline = require(ExpChat.Flags.FFlagExpChatRewriteInline)
local FFlagExpChatRewriteInlineIxpEnabled = require(ExpChat.Flags.FFlagExpChatRewriteInlineIxpEnabled)
local FFlagExpChatRewriteToggleAnalytics = require(ExpChat.Flags.FFlagExpChatRewriteToggleAnalytics)
local FStringExpChatRewriteInlineIxpLayer = require(ExpChat.Flags.FStringExpChatRewriteInlineIxpLayer)

local FIntExpChatWindowTransparencyRewriteInteractableThreshold = require(ExpChat.Flags.FIntExpChatWindowTransparencyRewriteInteractableThreshold)
local FFlagEnableInExpChatSummaryOnLua = require(ExpChat.Flags.FFlagEnableInExpChatSummaryOnLua)
local FFlagExpChatPolishSummaryMessageUI = require(ExpChat.Flags.FFlagExpChatPolishSummaryMessageUI)

local EngineFeatureExpChatGlobalChatEngineTelemetryEnabled = require(ExpChat.Flags.EngineFeatureExpChatGlobalChatEngineTelemetryEnabled)
local summaryMessageRichText = require(ExpChat.summaryMessageRichText)

local useCursor = UIBlox.App.SelectionCursor.useCursor

local Config = require(ExpChat.Config)

local Helpers = ExpChat.ChatWindow.Helpers
local getMessageSettings = require(Helpers.getMessageSettings)
local FFlagExpChatGlobalTabDefault = require(ExpChat.Flags.FFlagExpChatGlobalTabDefault)
local duplicateInvisibleText = require(Helpers.duplicateInvisibleText)

local Flags = ExpChat.Flags
local isExperienceChatUserProfileApiEnabled = require(Flags.isExperienceChatUserProfileApiEnabled)
local FIntExpChatVisibleARButtonPadding = require(Flags.FIntExpChatVisibleARButtonPadding)
local FIntExpChatDefaultARButtonPadding = require(Flags.FIntExpChatDefaultARButtonPadding)
local FFlagExpChatTopBannerForPresetChatAccess = require(Flags.FFlagExpChatTopBannerForPresetChatAccess)
local FFlagExpChatFixLocalUserVerifiedBadge = require(Flags.FFlagExpChatFixLocalUserVerifiedBadge)
local FFlagExpChatUnconditionalCombinedNameHook = require(Flags.FFlagExpChatUnconditionalCombinedNameHook)
local ExpChatShared = require(expChatParent.ExpChatShared)
local FFlagExpChatPresetChatEnabled = ExpChatShared.Flags.FFlagExpChatPresetChatEnabled
local GetFFlagTextChatEnableUniverseChatTabs = ExpChatShared.Flags.GetFFlagTextChatEnableUniverseChatTabs
local getPresetIconRichText = ExpChatShared.getPresetIconRichText
local useIsARButtonVisible = require(ExpChat.useIsARButtonVisible)
local isPresetMessage = ExpChatShared.isPresetMessage

function appendVerifiedBadge(text: string)
	return string.gsub(text, ":(%S-)$", Config.VERIFIED_EMOJI .. ":%1")
end

local function getNilName(_)
	return nil
end

local function fn(message)
	local v = getNilName
	local v2 = getNilName
	if
		(not GetFFlagTextChatEnableUniverseChatTabs() or message.textChannel ~= nil)
		and isExperienceChatUserProfileApiEnabled()
		and message.userId
	then
		local userId = tostring(message.userId)
		local namesByUserIds = UserProfileStore.get().fetchNamesByUserIds({ userId })
		local entry = namesByUserIds(false).data[1]
		v = entry.names.getDisplayName
		v2 = entry.names.getInExperienceCombinedName
	end
	local displayName = SignalsReact.useSignalBinding(v)
	local inExperienceCombinedName = SignalsReact.useSignalBinding(v2)
	return { displayName = displayName, inExperienceCombinedName = inExperienceCombinedName }
end

function trim(text)
	return text:match("^()%s*$") and "" or text:match("^%s*(.*%S)")
end

function getMessageText(useTranslation: boolean?, translation: string?, text: string?): string
	if translation == nil or translation == "" then
		return text or ""
	elseif useTranslation then
		return translation or ""
	end

	return text or ""
end

local function calculateTransparency(transparency, p) -- 3 equivalent calls inferred from this helper
	return transparency + p * (1 - transparency)
end

local function setTransparency(transparency, object) -- 12 equivalent calls inferred from this helper
	return object:map(function(value)
		if transparency == nil then return 1 end
		return calculateTransparency(transparency, value) -- inferred equivalent call
	end)
end

local function useARButtonRightPadding() -- 2 equivalent calls inferred from this helper
	if FFlagExpChatPresetChatEnabled and FFlagExpChatTopBannerForPresetChatAccess then
		local isARButtonVisible = useIsARButtonVisible()
		if isARButtonVisible then
			return FIntExpChatVisibleARButtonPadding
		end
		return FIntExpChatDefaultARButtonPadding
	end

	local chatStatusStore = GetChatStatusStore(false)
	local signalState = SignalsReact.useSignalState(chatStatusStore.getChatStatus)
	local result = showChatEnabledUI(signalState)
	if not isChatRegionLocked() and result then
		return FIntExpChatVisibleARButtonPadding
	end
	return FIntExpChatDefaultARButtonPadding
end

local function appendTrustedIndicator(text: string, trustedLabelText: string, item: number, textSize: number, tokens)
	local hex = tokens.Color.Shift.Shift_300.Color3:ToHex()
	local transparency = calculateTransparency(tokens.Color.Shift.Shift_300.Transparency, item) -- inferred equivalent call

	local color3Hex = tokens.Color.Content.Emphasis.Color3:ToHex()
	local transparency2 = calculateTransparency(tokens.Color.Content.Emphasis.Transparency, item) -- inferred equivalent call

	local v = textSize - 4

	local text2 = `<mark color='#{hex}' transparency='{transparency}'>`

	text2 = `{text2}<font transparency='1' weight='{600}' size='{v}'><stroke transparency='1'>_`

	text2 = `{text2}<font color='#{color3Hex}' transparency='{transparency2}'>{trustedLabelText}</font>`

	text2 = `{text2}_</stroke></font>`

	text2 = `{text2}</mark>`

	if string.find(text, ":([%S:]-)$") then
		return string.gsub(text, ":([%S:]-)$", ` {text2} :%1`)
	end
	return `{text} {text2}`
end

local trustedConnectionsStore = DataHydration.TrustedConnections.TrustedConnectionsStore.get()

local function applyStyleToText(tokens, messageText, message, textSize: number?) -- 1 equivalent call inferred from this helper
	local v = messageText or ""
	if message.chatActionType == TextChatMessageChatActionType.Summary then
		v = summaryMessageRichText.wrapInSummaryMutedStyle(
			summaryMessageRichText.getSummaryIconPrefix(textSize) .. " " .. v,
			tokens.Color.Content.Muted.Color3:ToHex(),
			textSize
		)
	end

	return v
end

local function fn2(props)
	if FFlagDebugMessageProfiling then
		debug.profilebegin("TranslatedTextMessage")
	end
	local messageId = props.message.messageId or "UNKNOWN_MESSAGE_ID"
	React.useEffect(function()
		expChatPerfTracker.finish(expChatPerfTracker.Events.MessageReceiveToWindowRenderInterval, {
			messageId = messageId,
		})
		expChatPerfTracker.finish(expChatPerfTracker.Events.MessageSendToWindowRenderInterval, {
			messageId = messageId,
		})
	end, { messageId })
	local isSpatialUIEnabled = props.isSpatialUIEnabled

	local textSize
	if isSpatialUIEnabled then
		textSize = props.chatWindowSettings.SpatialPanelTextSize
	else
		textSize = props.chatWindowSettings.TextSize
	end

	local localization = Localization.useLocalization({
		trustedLabelText = "CoreScripts.TextChat.ChatWindow.TrustedLabel",
		hereLabel = FFlagExpChatGlobalTabDefault and "CoreScripts.TextChat.ChannelTabs.Here" or nil,
		rewrittenLabelText = if FFlagExpChatRewriteInline then FStringInExpChatRewriteLabelKey else nil,
		defaultRewrittenLabelText = FFlagExpChatRewriteInline and "CoreScripts.TextChat.ChatWindow.RewrittenLabel"
			or nil,
	})

	local rewrittenLabelText
	if FFlagExpChatRewriteInline then
		if localization.rewrittenLabelText and localization.rewrittenLabelText ~= "" then
			rewrittenLabelText = localization.rewrittenLabelText
		else
			rewrittenLabelText = localization.defaultRewrittenLabelText
		end
	end
	local tokens = Foundation.Hooks.useTokens()

	local messageSettings = getMessageSettings(
		props.message,
		props.chatWindowSettings,
		if FFlagExpChatGlobalTabDefault then localization.hereLabel else nil
	)
	local showTranslationButton = props.showTranslationButton
	local useTranslation = messageSettings.useTranslation
	local messageText = getMessageText(useTranslation, messageSettings.translation, messageSettings.text)
	local messageEffects
	if isChatWindowEnlargeEnabled() then
		messageEffects = getMessageEffects(messageText)
		messageText = applyChatWindowMessageEffects(messageText, messageEffects)
	end
	local prefixText = messageSettings.prefixText or ""

	local result
	if FFlagExpChatUnconditionalCombinedNameHook then
		result = fn(props.message)
	elseif GetFFlagTextChatEnableUniverseChatTabs() and props.message.textChannel == nil then
		result = nil
	elseif isExperienceChatUserProfileApiEnabled() and props.message.userId then
		if FFlagDebugMessageProfiling then
			debug.profilebegin("useCombinedName")
		end
		result = fn(props.message)
		if FFlagDebugMessageProfiling then
			debug.profileend()
		end
	end

	local userId = props.message.userId and tostring(props.message.userId)
	local isHiddenMessage = if getFFlagExpChatExcludeFOMORenders() then props.message.isHiddenMessage else nil
	local computed = React.useMemo(function()
		return Signals.createComputed(function(p)
			local userId2 = Players.LocalPlayer and Players.LocalPlayer.UserId and tostring(Players.LocalPlayer.UserId)
			local v = userId2 and userId2 == userId
			local v2 = userId and userId ~= "" and not v and not isHiddenMessage

			return if v2 then trustedConnectionsStore.getIsTrustedConnection(userId).data(p) else nil
		end)
	end, { userId, isHiddenMessage })

	local signalBinding = SignalsReact.useSignalBinding(computed)

	local store = if EngineFeatureExpChatGlobalChatEngineTelemetryEnabled and not FFlagExpChatUseChannelTabsStore
		then useStore()
		else nil

	if getFFlagExpChatUseUpdatedMessageRendered() then
		React.useEffect(function()
			if
				props.message.textChatMessageInstance
				and shouldSendHighFrequencyTelemetry(fIntExpChatMessageRenderUserThrottlePermyriad)
				and (not getFFlagExpChatExcludeFOMORenders() or not props.message.isHiddenMessage)
				and (if FFlagExpChatReportHistoricalRenders then shouldReportMessageRender(props.message) else not props.message.isHistorical)
			then
				if EngineFeatureExpChatGlobalChatEngineTelemetryEnabled then
					local tabIndex = -1
					if FFlagExpChatUseChannelTabsStore then
						local channelTabsStore = GetChannelTabsStore(false)
						local channelTabsState = channelTabsStore.getChannelTabsState(false)
						local selectedTabName = channelTabsStore.getSelectedTabName(false)
						if selectedTabName and channelTabsState.allChannelTabs[selectedTabName] then
							tabIndex = channelTabsState.allChannelTabs[selectedTabName].tabIndex
						end
					else
						local channelTabs = store:getState().ChannelTabs
						local selectedTabName = channelTabs and channelTabs.selectedTabName
						if selectedTabName and channelTabs.allChannelTabs[selectedTabName] then
							tabIndex = channelTabs.allChannelTabs[selectedTabName].TabIndex
						end
					end

					if EngineFeatureTextChatReportEmojiTelemetryEnabled then
						local chatWindowMessageEffects
						if isChatWindowEnlargeEnabled() then
							chatWindowMessageEffects = getChatWindowMessageEffects(messageEffects)
						else
							chatWindowMessageEffects = {}
						end
						TextChatService:SendExpChatMessageClientRendered(
							props.message.textChatMessageInstance,
							"chat_window",
							tabIndex,
							"",
							chatWindowMessageEffects
						)
					else
						TextChatService:SendExpChatMessageClientRendered(
							props.message.textChatMessageInstance,
							"chat_window",
							tabIndex
						)
					end
				else
					TextChatService:SendExpChatMessageClientRendered(
						props.message.textChatMessageInstance,
						"chat_window"
					)
				end
			end
		end, {})
	end
	local bodyTextProperties = messageSettings.bodyTextProperties
	local prefixTextProperties = messageSettings.prefixTextProperties

	local textSize2 = if isSpatialUIEnabled then textSize else bodyTextProperties.TextSize
	local v = textSize2 - 2

	local udim
	if isChatWindowEnlargeEnabled() then
		udim = UDim2.fromOffset(0, getChatWindowPrefixOffset(messageEffects, prefixTextProperties.TextSize))
	end
	local chatWindowMessageLineHeight
	if FFlagExpChatMessageEffectChatWindowEnlargeLineHeight and isChatWindowEnlargeEnabled() then
		chatWindowMessageLineHeight = getChatWindowMessageLineHeight(
			messageEffects,
			textSize2,
			prefixTextProperties.TextSize
		)
	end

	local mapped = React.joinBindings(
		if result ~= nil then { result.displayName, result.inExperienceCombinedName } else {}
	):map(function(list)
		local item = list[1] or ""
		local item2 = list[2] or ""

		local text = prefixText

		if string.len(item) > 0 and string.len(item2) > 0 and item ~= item2 then
			text = string.gsub(text, item, item2)
		end

		if string.len(prefixText) > 0 and props.isUserVerified then
			text = appendVerifiedBadge(text)
		end

		return text
	end)
	local text = React.joinBindings({ mapped, signalBinding, props.textTransparency }):map(function(list)
		local item = list[1] or ""
		local item2 = list[2] or false
		local item3 = list[3]
		if item3 == nil then item3 = 1 end
		if string.len(prefixText) == 0 then
			return item
		end

		if item2 then
			item = appendTrustedIndicator(
				item,
				localization.trustedLabelText,
				item3,
				prefixTextProperties.TextSize,
				tokens
			)
		end

		return item
	end)
	local text2 = text:map(function(text)
		if string.len(prefixText) == 0 then
			return text
		end
		return trim(text)
	end)

	local text3 = text:map(function(value)
		local text = messageText
		if FFlagEnableInExpChatSummaryOnLua then
			text = applyStyleToText( -- inferred equivalent call
				tokens,
				messageText,
				props.message,
				if FFlagExpChatPolishSummaryMessageUI then textSize2 else nil
			)
		end

		if FFlagExpChatPresetChatEnabled and isPresetMessage(props.message) then
			text ..= ` {getPresetIconRichText(textSize2)}`
		end

		if string.len(prefixText) == 0 then
			return if FFlagEnableInExpChatSummaryOnLua then text else messageText
		end

		if showTranslationButton then
			text = if defineFastFlag then "     " .. text else "   " .. text
		end

		return duplicateInvisibleText(value, prefixTextProperties.FontFace, prefixTextProperties.TextSize) .. " "
			.. text
	end)

	if FFlagExpChatRewriteInline then
		text3 = React.joinBindings({ text3 }):map(function(list)
			local item = list[1] or ""
			if not props.wasRewritten then
				return item
			end

			local v
			if props.isRewriteMenuOpen then
				v = Foundation.Enums.IconName.ChevronLargeUp
			else
				v = Foundation.Enums.IconName.ChevronLargeDown
			end
			local v2 = prefixTextProperties.TextSize - 4
			local hex = tokens.Color.Content.Muted.Color3:ToHex()

			local text = `({rewrittenLabelText})`

			local text4 = `<font weight='600' family='rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json'>{v}</font>`

			return `{item} <font size='{v2}' color='#{hex}'>{text}<font transparency='1'><stroke transparency='1'>_</stroke></font>{text4}</font>`
		end)
	end

	local selectionImageObject = useCursor()
	local udim_2
	if FFlagExpChatMessageEffectChatWindowEnlargePadding and isChatWindowEnlargeEnabled() then
		udim_2 = UDim.new(
			0,
			if messageEffects and table.find(messageEffects, MessageEffect.ChatWindowEnlarge) then FIntExpChatMessageEffectChatWindowEnlargePaddingPixels else 0
		)
	end

	local uiPadding

	if FFlagEnableInExpChatRewrite then
		local arButtonRightPadding = useARButtonRightPadding() -- inferred equivalent call
		uiPadding = React.createElement("UIPadding", {
			PaddingRight = UDim.new(0, arButtonRightPadding),
			PaddingTop = udim_2,
			PaddingBottom = udim_2,
		})
	else
		local chatStatusStore = GetChatStatusStore(false)
		local signalState = SignalsReact.useSignalState(chatStatusStore.getChatStatus)
		local result2 = showChatEnabledUI(signalState)
		local v2 = not isChatRegionLocked() and result2

		uiPadding = React.createElement("UIPadding", {
			PaddingRight = UDim.new(
				0,
				if v2 then FIntExpChatVisibleARButtonPadding else FIntExpChatDefaultARButtonPadding
			),
			PaddingTop = udim_2,
			PaddingBottom = udim_2,
		})
	end

	local interactable
	if FFlagExpChatRewriteInline and props.wasRewritten then
		if props.chatWindowTransparencyBindable == nil then
			interactable = true
		elseif typeof(props.chatWindowTransparencyBindable) == "number" then
			interactable = props.chatWindowTransparencyBindable < FIntExpChatWindowTransparencyRewriteInteractableThreshold
		else
			interactable = props.chatWindowTransparencyBindable:map(function(value)
				return value < FIntExpChatWindowTransparencyRewriteInteractableThreshold
			end)
		end
	end

	local element = React.createElement("Frame", {
		BackgroundTransparency = 1,
		AutomaticSize = Enum.AutomaticSize.XY,
		Size = UDim2.new(1, 0, 0, 0),
		LayoutOrder = props.LayoutOrder,
	}, {
		UIPadding = uiPadding,
		TextMessage = React.createElement("Frame", {
			AutomaticSize = Enum.AutomaticSize.XY,
			Size = UDim2.new(1, 0, 0, 0),
			BackgroundTransparency = 1,
		}, {
			PrefixText = string.len(prefixText) > 0 and React.createElement("TextLabel", {
				AutomaticSize = Enum.AutomaticSize.XY,
				BackgroundTransparency = 1,
				FontFace = prefixTextProperties.FontFace,
				LineHeight = chatWindowMessageLineHeight,
				Position = udim,
				RichText = true,
				Text = text,
				TextColor3 = prefixTextProperties.TextColor3,
				TextSize = prefixTextProperties.TextSize,
				TextStrokeColor3 = prefixTextProperties.TextStrokeColor3,
				TextStrokeTransparency = setTransparency( -- inferred equivalent call
					prefixTextProperties.TextStrokeTransparency,
					props.textTransparency
				),

				TextTransparency = setTransparency(0, props.textTransparency), -- inferred equivalent call
				TextWrapped = true,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextYAlignment = Enum.TextYAlignment.Top,
			}, {
				UIGradient = prefixTextProperties.UIGradient ~= nil
					and React.createElement("UIGradient", prefixTextProperties.UIGradient),
			}),
			BodyText = React.createElement(
				FFlagExpChatRewriteInline and props.wasRewritten and "TextButton" or "TextLabel",
				{
					AutomaticSize = Enum.AutomaticSize.XY,
					BackgroundTransparency = 1,
					FontFace = bodyTextProperties.FontFace,
					LineHeight = chatWindowMessageLineHeight,
					RichText = true,
					Size = UDim2.new(1, 0, 0, 0),
					Text = text3,
					TextColor3 = bodyTextProperties.TextColor3,
					TextSize = textSize2,
					TextStrokeColor3 = bodyTextProperties.TextStrokeColor3,
					TextStrokeTransparency = setTransparency( -- inferred equivalent call
						bodyTextProperties.TextStrokeTransparency,
						props.textTransparency
					),

					TextTransparency = setTransparency(0, props.textTransparency), -- inferred equivalent call
					TextWrapped = true,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextYAlignment = Enum.TextYAlignment.Top,

					[React.Event.Activated] =
						if FFlagExpChatRewriteInline and props.wasRewritten then props.onTextBodyActivated else nil,

					Interactable = interactable,
				}
			),
			TextMessageButton = if string.len(prefixText) ~= 0
				then React.createElement("Frame", {
					BackgroundTransparency = 1,
					AutomaticSize = Enum.AutomaticSize.XY,
					Position = udim,
					Size = UDim2.new(1, 0, 0, 0),
				}, {
					Layout = React.createElement("UIListLayout", {
						FillDirection = Enum.FillDirection.Horizontal,
						SortOrder = Enum.SortOrder.LayoutOrder,
						Padding = UDim.new(0, 4),
					}),
					TextButton = React.createElement("TextButton", {
						AutomaticSize = Enum.AutomaticSize.XY,
						BackgroundTransparency = 1,
						FontFace = prefixTextProperties.FontFace,
						LineHeight = chatWindowMessageLineHeight,
						RichText = true,
						SelectionImageObject = selectionImageObject,
						Size = UDim2.new(0, 0, 0, 0),
						Text = text2,
						TextSize = prefixTextProperties.TextSize,
						TextStrokeTransparency = 1,
						TextTransparency = 1,
						TextWrapped = true,
						TextXAlignment = Enum.TextXAlignment.Left,
						TextYAlignment = Enum.TextYAlignment.Top,
						LayoutOrder = 1,

						[React.Event.Activated] = function()
							props.onTextMessageLabelButtonActivated(props.message)
						end,
					}),
					TranslationButton = if showTranslationButton
						then React.createElement("ImageButton", {
							BackgroundTransparency = 1,
							HoverImage = "rbxasset://textures/translateIconDark.png",
							Image = "rbxasset://textures/translateIcon.png",

							ImageTransparency = setTransparency(0, props.textTransparency), -- inferred equivalent call
							LayoutOrder = 2,
							PressedImage = "rbxasset://textures/translateIconDark.png",
							SelectionImageObject = selectionImageObject,
							Size = UDim2.new(0, v, 0, v),
							[React.Event.Activated] = function()
								props.onToggle(not props.message.useTranslation, props.message.messageId)
							end,
						})
						else nil,
				})
				else nil,
		}),
	})

	if FFlagDebugMessageProfiling then
		debug.profileend()
	end
	return element
end

local function TranslatedTextMessageWithToggle(_)
	return RoactRodux.connect(function() end, function(_)
		return {
			onToggle = function(flag: boolean, messageId: string)
				local messagesStore = GetMessagesStore(false)
				messagesStore.toggleMessageTranslation(flag, messageId)
			end,
		}
	end)(fn2)
end

local function RewriteLabelWithButton(props)
	local tokens = Foundation.Hooks.useTokens()
	local localization = Localization.useLocalization({
		rewrittenLabelText = FStringInExpChatRewriteLabelKey,
		defaultRewrittenLabelText = "CoreScripts.TextChat.ChatWindow.RewrittenLabel",
	})
	local rewrittenLabelText
	if localization.rewrittenLabelText and localization.rewrittenLabelText ~= "" then
		rewrittenLabelText = localization.rewrittenLabelText
	else
		rewrittenLabelText = localization.defaultRewrittenLabelText
	end
	return React.createElement(Foundation.View, {
		tag = "size-full-0 auto-y row align-y-center gap-xsmall",
		LayoutOrder = props.LayoutOrder,
	}, {
		Label = React.createElement(Foundation.Text, {
			Text = "(" .. rewrittenLabelText .. ")",
			tag = "size-0-0 auto-xy text-caption-small text-align-x-left",
			LayoutOrder = 1,
			RichText = true,
			textStyle = {
				Color3 = tokens.Color.Content.Muted.Color3,
				Transparency = setTransparency(tokens.Color.Content.Muted.Transparency, props.textTransparency), -- inferred equivalent call
			},
			stroke = {
				Color = Color3.fromRGB(0, 0, 0),
				Transparency = setTransparency(0.5, props.textTransparency), -- inferred equivalent call
				Thickness = tokens.Stroke.Thin,
			},
		}),

		IconButton = React.createElement(Foundation.IconButton, {
			size = Foundation.Enums.InputSize.XSmall,
			icon = if props.isRewriteMenuOpen
				then Foundation.Enums.IconName.ChevronLargeUp
				else Foundation.Enums.IconName.ChevronLargeDown,
			variant = Foundation.Enums.ButtonVariant.Utility,
			isCircular = true,
			LayoutOrder = 2,
			Visible = props.textTransparency:map(function(value)
				return value < 1
			end),
			onActivated = props.onActivated,
		}),
	})
end

local function TranslatedTextMessageWrapper(props)
	local messageSettings = getMessageSettings(props.message, props.chatWindowSettings)
	local showTranslationButton = props.showTranslationButton

	local tokens

	local state
	local callback
	local originalText
	local showOriginalText = false
	local wasRewritten = false
	local v = 0
	local rewrittenReasonLabelText = ""
	if FFlagEnableInExpChatRewrite then
		local arButtonRightPadding = useARButtonRightPadding() -- inferred equivalent call
		v = math.max(arButtonRightPadding - FIntExpChatDefaultARButtonPadding, 0)
		local localization = Localization.useLocalization({
			rewrittenReasonLabelText = FStringInExpChatRewriteReasonKey,
			defaultRewrittenReasonLabelText = "CoreScripts.TextChat.ChatWindows.RewrittenReasonLabel",
		})
		if localization.rewrittenReasonLabelText and localization.rewrittenReasonLabelText ~= "" then
			rewrittenReasonLabelText = localization.rewrittenReasonLabelText
		else
			rewrittenReasonLabelText = localization.defaultRewrittenReasonLabelText
		end
		tokens = Foundation.Hooks.useTokens()
		local setState
		state, setState = React.useState(false)

		wasRewritten = messageSettings.wasRewritten
		originalText = messageSettings.originalText
		showOriginalText = wasRewritten and originalText ~= nil and originalText ~= ""

		callback = React.useCallback(function()
			if FFlagExpChatRewriteToggleAnalytics then
				ExpChatShared.Analytics:TelemetryLogEvent(ExpChatShared.Analytics.RewriteDropdownToggledConfig, {
					messageId = props.message.messageId,
					isDropdownOpen = tostring(state),
					showOriginalText = tostring(showOriginalText),
				}, ExpChatShared.Analytics.DefaultStandardizedFields)
			end
			setState(function(flag)
				return not flag
			end)
		end, { state, showOriginalText, props.message.messageId })

		if FFlagExpChatRewriteInlineIxpEnabled then
			React.useEffect(function()
				if wasRewritten then
					IXPService:LogFlagLinkedUserLayerExposure(FStringExpChatRewriteInlineIxpLayer)
				end
			end, { wasRewritten })
		end
	end

	local props2 = props
	if FFlagExpChatRewriteInline and wasRewritten then
		props2 = Dictionary.join(props2, {
			isRewriteMenuOpen = state,
			wasRewritten = wasRewritten,
			onTextBodyActivated = callback,
			LayoutOrder = 1,
		})
	elseif FFlagEnableInExpChatRewrite and wasRewritten then
		props2 = Dictionary.join(props2, { LayoutOrder = 1 })
	end
	local translatedTextMessage
	if showTranslationButton then
		translatedTextMessage = React.createElement(TranslatedTextMessageWithToggle, props2)
	else
		translatedTextMessage = React.createElement(fn2, props2)
	end

	if FFlagEnableInExpChatRewrite and wasRewritten then
		return (React.createElement(Foundation.View, {
			tag = `size-full-0 auto-y align-y-top col{FFlagExpChatRewriteInline and " gap-xsmall" or ""}`,
			LayoutOrder = props.LayoutOrder,
		}, {
			UIPadding = if state then React.createElement("UIPadding", {
				PaddingBottom = UDim.new(0, 4),
			}) else nil,

			TranslatedTextMessage = translatedTextMessage,
			RewriteLabelWithButton = if wasRewritten and not FFlagExpChatRewriteInline
				then React.createElement(RewriteLabelWithButton, {
					onActivated = callback,
					isRewriteMenuOpen = state,
					transparencyValue = props.transparencyValue,
					textTransparency = props.textTransparency,
					LayoutOrder = 2,
				})
				else nil,

			DropdownMenu = if state
				then React.createElement(Foundation.View, {
					tag = "align-x-left col radius-medium gap-xxsmall padding-small",
					AutomaticSize = Enum.AutomaticSize.Y,
					Size = UDim2.new(1, -FIntExpChatDefaultARButtonPadding, 0, 0),
					LayoutOrder = 3,
					backgroundStyle = {
						Color3 = tokens.Color.Common.Scrim.Color3,
						Transparency = setTransparency(0.7, props.transparencyValue), -- inferred equivalent call
					},
				}, {
					OriginalText = if showOriginalText
						then React.createElement(Foundation.Text, {
							Text = originalText,
							tag = "text-body-small text-align-x-left",
							AutomaticSize = Enum.AutomaticSize.Y,
							Size = UDim2.new(1, -v, 0, 0),
							LayoutOrder = 1,
							RichText = true,
							TextWrapped = true,
							textStyle = {
								Color3 = tokens.Color.Content.Muted.Color3,
								Transparency = setTransparency( -- inferred equivalent call
									tokens.Color.Content.Muted.Transparency,
									props.textTransparency
								),
							},

							stroke = {
								Color = Color3.fromRGB(0, 0, 0),
								Transparency = setTransparency(0.5, props.textTransparency), -- inferred equivalent call
								Thickness = tokens.Stroke.Thin,
							},
						})
						else nil,

					Divider = if showOriginalText
						then React.createElement(Foundation.Divider, {
							orientation = Foundation.Enums.Orientation.Horizontal,
							LayoutOrder = 2,
							Visible = props.textTransparency:map(function(value)
								return value < 1
							end),
							DividerVariant = Foundation.Enums.DividerVariant.Default,
						})
						else nil,

					ReasoningText = React.createElement(Foundation.Text, {
						Text = rewrittenReasonLabelText,
						tag = "text-body-small text-align-x-left",
						AutomaticSize = Enum.AutomaticSize.Y,
						Size = UDim2.new(1, -v, 0, 0),
						LayoutOrder = 3,
						RichText = true,
						TextWrapped = true,
						textStyle = {
							Color3 = tokens.Color.Content.Default.Color3,
							Transparency = setTransparency( -- inferred equivalent call
								tokens.Color.Content.Default.Transparency,
								props.textTransparency
							),
						},

						stroke = {
							Color = Color3.fromRGB(0, 0, 0),
							Transparency = setTransparency(0.5, props.textTransparency), -- inferred equivalent call
							Thickness = tokens.Stroke.Thin,
						},
					}),
				})
				else nil,
		}))
	end
	return translatedTextMessage
end

local function areEqual(props, props2)
	local flag = props.message.text == props2.message.text
		and props.message.prefixText == props2.message.prefixText
		and props.message.translation == props2.message.translation
		and props.message.useTranslation == props2.message.useTranslation
		and props.message.messageId == props2.message.messageId
		and (
			not FFlagExpChatFixLocalUserVerifiedBadge
			or props.message.userId == props2.message.userId and props.isUserVerified == props2.isUserVerified
		)
		and props.chatWindowSettings == props2.chatWindowSettings
		and (
			not FFlagEnableInExpChatRewrite
			or props.message.wasRewritten == props2.message.wasRewritten
				and props.message.originalText == props2.message.originalText
		)
		and (
			not FFlagExpChatRewriteInline
			or props.chatWindowTransparencyBindable == props2.chatWindowTransparencyBindable
		)
		and (not FFlagEnableInExpChatSummaryOnLua or props.message.chatActionType == props2.message.chatActionType)
		and (not FFlagExpChatPresetChatEnabled or props.message.presetId == props2.message.presetId)
	if flag then
		if FFlagExpChatRenderHistoricalMessages and props2.message.isHistorical then
			flag = props.LayoutOrder == props2.LayoutOrder
		else
			flag = true
		end
	end

	return flag
end

return React.memo(TranslatedTextMessageWrapper, areEqual)