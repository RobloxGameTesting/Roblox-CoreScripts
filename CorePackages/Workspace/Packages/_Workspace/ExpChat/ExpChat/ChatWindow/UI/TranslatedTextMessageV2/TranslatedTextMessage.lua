local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent

local ExpChatShared = require(parent.ExpChatShared)
local Foundation = require(parent.Foundation)
local React = require(parent.React)
local UIBlox = require(parent.UIBlox)

local Localization = require(ExpChat.Localization)

local Flags = ExpChat.Flags
local FFlagDebugMessageProfiling = require(Flags.FFlagDebugMessageProfiling)
local FFlagEnableInExpChatRewrite = require(Flags.FFlagEnableInExpChatRewrite)
local FFlagExpChatRewriteInline = require(Flags.FFlagExpChatRewriteInline)
local FFlagExpChatRewriteToggleAnalytics = require(Flags.FFlagExpChatRewriteToggleAnalytics)
local FStringInExpChatRewriteLabelKey = require(Flags.FStringInExpChatRewriteLabelKey)

local FIntExpChatWindowTransparencyRewriteInteractableThreshold = require(Flags.FIntExpChatWindowTransparencyRewriteInteractableThreshold)

local FFlagEnableInExpChatSummaryOnLuaForTranslatedMessageV2 = require(Flags.FFlagEnableInExpChatSummaryOnLuaForTranslatedMessageV2)
local FFlagExpChatPolishSummaryMessageUI = require(Flags.FFlagExpChatPolishSummaryMessageUI)
local FFlagExpChatPresetChatEnabled = ExpChatShared.Flags.FFlagExpChatPresetChatEnabled
local isChatWindowEnlargeEnabled = require(ExpChat.isChatWindowEnlargeEnabled)

local FFlagExpChatMessageEffectChatWindowEnlargePadding = require(Flags.FFlagExpChatMessageEffectChatWindowEnlargePadding)

local FFlagExpChatMessageEffectChatWindowEnlargeLineHeight = require(Flags.FFlagExpChatMessageEffectChatWindowEnlargeLineHeight)

local FIntExpChatMessageEffectChatWindowEnlargePaddingPixels = require(Flags.FIntExpChatMessageEffectChatWindowEnlargePaddingPixels)
local getPresetIconRichText = ExpChatShared.getPresetIconRichText
local TextChatMessageChatActionType = require(ExpChat.TextChatMessageChatActionType)
local summaryMessageRichText = require(ExpChat.summaryMessageRichText)

local RewriteToggle = require(script.Parent.RewriteToggle)

local GetMessagesStore = require(ExpChat.Stores.GetMessagesStore)
local GetRewriteDropdownStore = require(ExpChat.Stores.GetRewriteDropdownStore)

local MessageEffect = require(ExpChat.MessageEffects.MessageEffect)
local getMessageTextSize = require(parent.ChatUIPrimitives).Utils.getMessageTextSize

local useFinishChatWindowMessageRenderIntervals = require(parent.ChatUIPrimitives).Hooks.useFinishChatWindowMessageRenderIntervals
local applyChatWindowMessageEffects = require(ExpChat.MessageEffects.applyChatWindowMessageEffects)
local getChatWindowPrefixOffset = require(ExpChat.MessageEffects.getChatWindowPrefixOffset)
local getChatWindowMessageLineHeight = require(ExpChat.MessageEffects.getChatWindowMessageLineHeight)

local useCursor = UIBlox.App.SelectionCursor.useCursor

local Config = require(ExpChat.Config)

local Helpers = ExpChat.ChatWindow.Helpers
local duplicateInvisibleText = require(Helpers.duplicateInvisibleText)
local mergeBindableScalar = require(Helpers.mergeBindableScalar)

local function calculateTransparency(transparency: number, item: number): number -- 2 equivalent calls inferred from this helper
	return transparency + item * (1 - transparency)
end

local function appendVerifiedBadge(text: string) -- 1 equivalent call inferred from this helper
	return string.gsub(text, ":(%S-)$", Config.VERIFIED_EMOJI .. ":%1")
end

local function trim(text: string)
	return text:match("^()%s*$") and "" or text:match("^%s*(.*%S)")
end

local function getPropertyFromObjBinding(object, key: string) -- 17 equivalent calls inferred from this helper
	return object:map(function(value)
		return if value then value[key] else nil
	end)
end

local function appendTrustedIndicator(
	text: string,
	trustedLabelText: string,
	guiObject: number,
	textSize: number,
	tokens
)
	local hex = tokens.Color.Shift.Shift_300.Color3:ToHex()
	local transparency = calculateTransparency(tokens.Color.Shift.Shift_300.Transparency, guiObject) -- inferred equivalent call

	local color3Hex = tokens.Color.Content.Emphasis.Color3:ToHex()
	local transparency2 = calculateTransparency(tokens.Color.Content.Emphasis.Transparency, guiObject) -- inferred equivalent call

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

local function TranslatedTextMessage(props)
	if FFlagDebugMessageProfiling then
		debug.profilebegin("TranslatedTextMessage")
	end

	local isSpatialUIEnabled = props.isSpatialUIEnabled
	local messageTextSize = getMessageTextSize(props.chatWindowSettings, isSpatialUIEnabled)

	local localization = Localization.useLocalization({
		trustedLabelText = "CoreScripts.TextChat.ChatWindow.TrustedLabel",
		rewrittenLabelText =
			if FFlagExpChatRewriteInline and FFlagEnableInExpChatRewrite then FStringInExpChatRewriteLabelKey else nil,

		defaultRewrittenLabelText = FFlagExpChatRewriteInline
			and FFlagEnableInExpChatRewrite
			and "CoreScripts.TextChat.ChatWindow.RewrittenLabel"
			or nil,
	})

	local rewrittenLabelText
	if FFlagExpChatRewriteInline and FFlagEnableInExpChatRewrite then
		if localization.rewrittenLabelText and localization.rewrittenLabelText ~= "" then
			rewrittenLabelText = localization.rewrittenLabelText
		else
			rewrittenLabelText = localization.defaultRewrittenLabelText
		end
	end
	local tokens = Foundation.Hooks.useTokens()

	local callback = React.useCallback(function()
		return if props.message and props.message.current then props.message.current.messageId else nil
	end, { props.message })

	local finishChatWindowMessageRenderIntervals = useFinishChatWindowMessageRenderIntervals(callback)
	local callback2 = React.useCallback(function(guiObject)
		if guiObject and guiObject.Text and guiObject.Text ~= "" then
			finishChatWindowMessageRenderIntervals()
		end
	end, { finishChatWindowMessageRenderIntervals })

	local callback3 = React.useCallback(function()
		props.onTextMessageLabelButtonActivated(props.message.current)
	end, { props.onTextMessageLabelButtonActivated })

	local callback4 = React.useCallback(function()
		local current = props.message.current
		local messagesStore = GetMessagesStore(false)
		messagesStore.toggleMessageTranslation(not current.useTranslation, current.messageId)
	end, {})

	local onActivated
	if FFlagEnableInExpChatRewrite then
		onActivated = React.useCallback(function()
			local current = props.message.current
			if current and current.messageId then
				local rewriteDropdownStore = GetRewriteDropdownStore(false)
				if FFlagExpChatRewriteToggleAnalytics then
					local isDropdownOpen = rewriteDropdownStore.getOpenMessageId(false) == current.messageId
					local showOriginalText = current.wasRewritten
						and current.originalText ~= nil
						and current.originalText ~= ""
					ExpChatShared.Analytics:TelemetryLogEvent(ExpChatShared.Analytics.RewriteDropdownToggledConfig, {
						messageId = current.messageId,
						isDropdownOpen = tostring(isDropdownOpen),
						showOriginalText = tostring(showOriginalText),
					}, ExpChatShared.Analytics.DefaultStandardizedFields)
				end
				rewriteDropdownStore.toggleDropdown(current.messageId)
			end
		end, { props.message })
	end

	local list = { props.originalPrefixText, props.isUserVerified }
	table.insert(list, props.isTrustedConnection)
	table.insert(list, props.textTransparency)
	table.insert(list, props.prefixTextProperties)

	local text = React.joinBindings(list):map(function(guiObjects)
		local guiObject = guiObjects[1]
		local guiObject2 = guiObjects[2]

		local currentGuiObject = guiObject
		if string.len(guiObject) > 0 then
			if guiObject2 then
				currentGuiObject = appendVerifiedBadge(currentGuiObject) -- inferred equivalent call
			end
			local guiObject3 = guiObjects[3] or false
			local guiObject4 = if guiObjects[4] == nil then 1 else guiObjects[4]
			local guiObject5 = guiObjects[5]

			if guiObject3 then
				currentGuiObject = appendTrustedIndicator(
					currentGuiObject,
					localization.trustedLabelText,
					guiObject4,
					guiObject5.TextSize,
					tokens
				)
			end
		end

		return currentGuiObject
	end)

	local text2 = text:map(trim)

	local textSize = props.bodyTextProperties:map(function(guiObject)
		return if isSpatialUIEnabled then messageTextSize else guiObject.TextSize
	end)

	local list2 = {
		text,
		props.shouldShowTranslationToggle,
		props.originalBodyText,
		props.prefixTextProperties,
	}
	if FFlagExpChatRewriteInline and FFlagEnableInExpChatRewrite then
		table.insert(list2, props.wasRewritten)
		table.insert(list2, props.isRewriteWindowOpen)
	end
	local index
	if FFlagEnableInExpChatSummaryOnLuaForTranslatedMessageV2 then
		index = #list2 + 1
		table.insert(list2, props.chatActionType)
	end
	local index2
	if FFlagExpChatPolishSummaryMessageUI or FFlagExpChatPresetChatEnabled then
		index2 = #list2 + 1
		table.insert(list2, textSize)
	end
	local v
	if FFlagExpChatPresetChatEnabled and props.isPresetMessage ~= nil then
		v = #list2 + 1
		table.insert(list2, props.isPresetMessage)
	end
	local v2
	if isChatWindowEnlargeEnabled() and props.effects ~= nil then
		v2 = #list2 + 1
		table.insert(list2, props.effects)
	end

	local text3 = React.joinBindings(list2):map(function(list)
		local text = list[1]
		local item = list[2]
		local item2 = list[3]
		local item3 = list[4]

		local text3 = item2
		if isChatWindowEnlargeEnabled() and v2 ~= nil then
			text3 = applyChatWindowMessageEffects(text3, list[v2])
		end
		if FFlagExpChatPresetChatEnabled and v ~= nil and list[v] then
			text3 ..= ` {getPresetIconRichText(list[index2])}`
		end

		if
			FFlagEnableInExpChatSummaryOnLuaForTranslatedMessageV2
			and list[index] == TextChatMessageChatActionType.Summary
		then
			local item4
			if FFlagExpChatPolishSummaryMessageUI then
				item4 = list[index2]
			end
			text3 = summaryMessageRichText.wrapInSummaryMutedStyle(
				summaryMessageRichText.getSummaryIconPrefix(item4) .. " " .. text3,
				tokens.Color.Content.Muted.Color3:ToHex(),
				item4
			)
		end

		if string.len(text) > 0 then
			if item then
				text3 = "     " .. text3
			end

			text3 = duplicateInvisibleText(text, item3.FontFace, item3.TextSize) .. " " .. text3
		end

		if FFlagExpChatRewriteInline and FFlagEnableInExpChatRewrite then
			local item4 = list[5]
			local item5 = list[6]
			if item4 then
				local v3
				if item5 then
					v3 = Foundation.Enums.IconName.ChevronLargeUp
				else
					v3 = Foundation.Enums.IconName.ChevronLargeDown
				end
				local v4 = item3.TextSize - 4
				local hex = tokens.Color.Content.Muted.Color3:ToHex()
				local text4 = `({rewrittenLabelText})`

				local text5 = `<font weight='600' family='rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json'>{v3}</font>`

				text3 = `{text3} <font size='{v4}' color='#{hex}'>{text4}<font transparency='1'><stroke transparency='1'>_</stroke></font>{text5}</font>`
			end
		end

		return text3
	end)

	local size = textSize:map(function(value)
		return UDim2.new(0, value - 2, 0, value - 2)
	end)
	local visible = props.originalPrefixText:map(function(text)
		return string.len(text) > 0
	end)
	local property = getPropertyFromObjBinding(props.prefixTextProperties, "UIGradient") -- inferred equivalent call

	local position
	if isChatWindowEnlargeEnabled() and props.effects ~= nil then
		position = React.joinBindings({ props.effects, props.prefixTextProperties }):map(function(list)
			return UDim2.fromOffset(0, getChatWindowPrefixOffset(list[1], list[2].TextSize))
		end)
	end
	local lineHeight

	if
		FFlagExpChatMessageEffectChatWindowEnlargeLineHeight
		and isChatWindowEnlargeEnabled()
		and props.effects ~= nil
	then
		lineHeight = React.joinBindings({ props.effects, textSize, props.prefixTextProperties }):map(function(list)
			return getChatWindowMessageLineHeight(list[1], list[2], list[3].TextSize)
		end)
	end

	local wasRewrittenVisible
	local v3
	if FFlagEnableInExpChatRewrite then
		local wasRewritten = props.wasRewritten

		wasRewrittenVisible = wasRewritten:map(function(value)
			return value and not FFlagExpChatRewriteInline
		end)

		if FFlagExpChatRewriteInline then
			local chatWindowTransparencyBindable = props.chatWindowTransparencyBindable
			if chatWindowTransparencyBindable == nil then
				v3 = wasRewritten
			elseif typeof(chatWindowTransparencyBindable) == "number" then
				local flag = chatWindowTransparencyBindable < FIntExpChatWindowTransparencyRewriteInteractableThreshold
				v3 = wasRewritten:map(function(value)
					return value and flag
				end)
			else
				v3 = React.joinBindings({
					wasRewritten,
					chatWindowTransparencyBindable,
				}):map(function(list)
					return list[1] and list[2] < FIntExpChatWindowTransparencyRewriteInteractableThreshold
				end)
			end
		end
	end

	local selectionImageObject = useCursor()
	local mapped
	if FFlagExpChatMessageEffectChatWindowEnlargePadding and isChatWindowEnlargeEnabled() and props.effects ~= nil then
		mapped = props.effects:map(function(list)
			return UDim.new(
				0,
				if list and table.find(list, MessageEffect.ChatWindowEnlarge) then FIntExpChatMessageEffectChatWindowEnlargePaddingPixels else 0
			)
		end)
	end

	local element = React.createElement("Frame", {
		BackgroundTransparency = 1,
		AutomaticSize = Enum.AutomaticSize.XY,
		Size = UDim2.new(1, 0, 0, 0),
		LayoutOrder = props.layoutOrder,
		Visible = props.visible,
	}, {
		UIPadding = React.createElement("UIPadding", {
			PaddingRight = props.arButtonPadding,
			PaddingTop = mapped,
			PaddingBottom = mapped,
		}),
		ColumnLayout = if FFlagEnableInExpChatRewrite and not FFlagExpChatRewriteInline
			then React.createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Vertical,
				SortOrder = Enum.SortOrder.LayoutOrder,
			})
			else nil,

		TextMessage = React.createElement("Frame", {
			AutomaticSize = Enum.AutomaticSize.XY,
			Size = UDim2.new(1, 0, 0, 0),
			BackgroundTransparency = 1,
			LayoutOrder = if FFlagEnableInExpChatRewrite then 1 else nil,
		}, {
			PrefixText = React.createElement("TextLabel", {
				AutomaticSize = Enum.AutomaticSize.XY,
				BackgroundTransparency = 1,
				FontFace = getPropertyFromObjBinding(props.prefixTextProperties, "FontFace"), -- inferred equivalent call
				LineHeight = lineHeight,
				Position = position,
				RichText = true,
				Text = text,
				TextColor3 = getPropertyFromObjBinding(props.prefixTextProperties, "TextColor3"), -- inferred equivalent call
				TextSize = getPropertyFromObjBinding(props.prefixTextProperties, "TextSize"), -- inferred equivalent call
				TextStrokeColor3 = getPropertyFromObjBinding(props.prefixTextProperties, "TextStrokeColor3"), -- inferred equivalent call
				TextStrokeTransparency = mergeBindableScalar(
					getPropertyFromObjBinding(props.prefixTextProperties, "TextStrokeTransparency"), -- inferred equivalent call
					props.textTransparency
				),
				TextTransparency = mergeBindableScalar(0, props.textTransparency),
				TextWrapped = true,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextYAlignment = Enum.TextYAlignment.Top,
				Visible = visible,
			}, {
				UIGradient = React.createElement("UIGradient", {
					Enabled = getPropertyFromObjBinding(property, "Enabled"), -- inferred equivalent call
					Color = getPropertyFromObjBinding(property, "Color"), -- inferred equivalent call
					Offset = getPropertyFromObjBinding(property, "Offset"), -- inferred equivalent call
					Rotation = getPropertyFromObjBinding(property, "Rotation"), -- inferred equivalent call
					Transparency = getPropertyFromObjBinding(property, "Transparency"), -- inferred equivalent call
				}),
			}),
			BodyText = React.createElement(
				FFlagExpChatRewriteInline and FFlagEnableInExpChatRewrite and "TextButton" or "TextLabel",
				{
					AutomaticSize = Enum.AutomaticSize.XY,
					BackgroundTransparency = 1,
					FontFace = getPropertyFromObjBinding(props.bodyTextProperties, "FontFace"), -- inferred equivalent call
					LineHeight = lineHeight,
					RichText = true,
					Size = UDim2.new(1, 0, 0, 0),
					Text = text3,
					TextColor3 = getPropertyFromObjBinding(props.bodyTextProperties, "TextColor3"), -- inferred equivalent call
					TextSize = textSize,
					TextStrokeColor3 = getPropertyFromObjBinding(props.bodyTextProperties, "TextStrokeColor3"), -- inferred equivalent call
					TextStrokeTransparency = mergeBindableScalar(
						getPropertyFromObjBinding(props.bodyTextProperties, "TextStrokeTransparency"), -- inferred equivalent call
						props.textTransparency
					),
					TextTransparency = mergeBindableScalar(0, props.textTransparency),
					TextWrapped = true,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextYAlignment = Enum.TextYAlignment.Top,
					[React.Change.Text] = callback2,
					[React.Event.Activated] =
						if FFlagExpChatRewriteInline and FFlagEnableInExpChatRewrite then onActivated else nil,

					Interactable = if FFlagExpChatRewriteInline and FFlagEnableInExpChatRewrite then v3 else nil,
				}
			),

			TextMessageButton = React.createElement("Frame", {
				BackgroundTransparency = 1,
				AutomaticSize = Enum.AutomaticSize.XY,
				Position = position,
				Size = UDim2.new(1, 0, 0, 0),
				Visible = visible,
			}, {
				Layout = React.createElement("UIListLayout", {
					FillDirection = Enum.FillDirection.Horizontal,
					SortOrder = Enum.SortOrder.LayoutOrder,
					Padding = UDim.new(0, 4),
				}),
				TextButton = React.createElement("TextButton", {
					AutomaticSize = Enum.AutomaticSize.XY,
					BackgroundTransparency = 1,
					FontFace = getPropertyFromObjBinding(props.prefixTextProperties, "FontFace"), -- inferred equivalent call
					LineHeight = lineHeight,
					RichText = true,
					SelectionImageObject = selectionImageObject,
					Size = UDim2.new(0, 0, 0, 0),
					Text = text2,
					TextSize = getPropertyFromObjBinding(props.prefixTextProperties, "TextSize"), -- inferred equivalent call
					TextStrokeTransparency = 1,
					TextTransparency = 1,
					TextWrapped = true,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextYAlignment = Enum.TextYAlignment.Top,
					LayoutOrder = 1,
					[React.Event.Activated] = callback3,
				}),
				TranslationButton = React.createElement("ImageButton", {
					BackgroundTransparency = 1,
					HoverImage = "rbxasset://textures/translateIconDark.png",
					Image = "rbxasset://textures/translateIcon.png",

					ImageTransparency = mergeBindableScalar(0, props.textTransparency),
					LayoutOrder = 2,
					PressedImage = "rbxasset://textures/translateIconDark.png",
					SelectionImageObject = selectionImageObject,
					Size = size,
					Visible = props.shouldShowTranslationToggle,
					[React.Event.Activated] = callback4,
				}),
			}),
		}),

		RewriteToggle = if FFlagEnableInExpChatRewrite and not FFlagExpChatRewriteInline
			then React.createElement(RewriteToggle, {
				isRewriteMenuOpen = props.isRewriteWindowOpen,
				textTransparency = props.textTransparency,
				onActivated = onActivated,
				LayoutOrder = 2,
				Visible = wasRewrittenVisible,
			})
			else nil,
	})

	if FFlagDebugMessageProfiling then
		debug.profileend()
	end
	return element
end

return React.memo(TranslatedTextMessage)