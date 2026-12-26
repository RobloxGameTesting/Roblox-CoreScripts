local ChatUIPrimitives = script:FindFirstAncestor("ChatUIPrimitives")
local parent = ChatUIPrimitives.Parent

local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)
local Foundation = require(parent.Foundation)

local Types = require(ChatUIPrimitives.Types)
local useStableSignal = require(ChatUIPrimitives.Hooks.useStableSignal)
local formatInlineIcon = require(ChatUIPrimitives.Utils.formatInlineIcon)
local resolveDisplayText = require(ChatUIPrimitives.Translation.resolveDisplayText)
local useTranslateToggle = require(ChatUIPrimitives.Translation.useTranslateToggle)
local TextChannelWindowPerfTracker = require(ChatUIPrimitives.Telemetry.TextChannelWindowPerfTracker)
local RewriteToggle = require(script.Parent.RewriteToggle)
local TranslateHitOverlay = require(script.Parent.TranslateHitOverlay)
local FFlagTCWTranslationSupport = require(ChatUIPrimitives.Flags.FFlagTCWTranslationSupport)
local FFlagExpChatLazyMountRewriteToggle = require(ChatUIPrimitives.Flags.FFlagExpChatLazyMountRewriteToggle)
local FFlagExpChatLatestUsernameWithoutRender = require(ChatUIPrimitives.Flags.FFlagExpChatLatestUsernameWithoutRender)
local useLatestUsername = require(script.Parent.useLatestUsername)
local SelectableUsername = require(script.Parent.SelectableUsername)

local IconName = Foundation.Enums.IconName
local useSignalBinding = SignalsReact.useSignalBinding

local signal = Signals.createSignal(nil)

local function noop() end

local v = { affordance = Foundation.Enums.StateLayerAffordance.None }

local function ceilToEven(x: number): number -- 1 equivalent call inferred from this helper
	local v = math.ceil(x)
	if v % 2 == 1 then
		v += 1
	end
	return math.max(0, v)
end

local function builderIconSize(fontSize: number): string -- 2 equivalent calls inferred from this helper
	return tostring(ceilToEven(fontSize * 3 / 4)) -- inferred equivalent call
end

local function getPresetBoltIconAttributes(fontSize: number) -- 1 equivalent call inferred from this helper
	return { weight = "700", size = builderIconSize(fontSize) } -- inferred equivalent call
end

local function TextLineEntry(props)
	local tokens = Foundation.Hooks.useTokens()

	local text = React.useMemo(function(): string
		local color3 = tokens.DarkMode.Content.Muted.Color3
		return string.format(
			'<font color="rgb(%d,%d,%d)">',
			math.round(color3.R * 255),
			math.round(color3.G * 255),
			math.round(color3.B * 255)
		)
	end, { tokens })

	local computed = React.useMemo(function()
		return Signals.createComputed(function(p)
			local messageId = props.getMessageId(p)
			if not messageId then
				return nil
			end
			return props.getMessagesMap(p)[messageId]
		end)
	end, { props.getMessageId, props.getMessagesMap })

	local stableSignal, fn = useStableSignal(false)

	local signalState = SignalsReact.useSignalState(props.getMessageId)
	React.useEffect(function()
		fn(false)
	end, { signalState, fn })
	React.useEffect(function()
		if signalState then
			TextChannelWindowPerfTracker.finishMessageIntervals(signalState)
		end
	end, { signalState })

	local messageBinding = useSignalBinding(computed)
	local layoutOrder = useSignalBinding(props.getLayoutOrder)
	local showOriginal = SignalsReact.useSignalState(stableSignal)

	local signalState2 = SignalsReact.useSignalState(computed)

	local ref = React.useRef(nil)
	local buttonRef = ref
	if FFlagExpChatLatestUsernameWithoutRender then
		buttonRef = useLatestUsername(props.getMessageId, props.getLatestMessageId, props.reportLatestUsername)
	end

	local signalState3 = SignalsReact.useSignalState(
		if FFlagExpChatLatestUsernameWithoutRender then signal else props.getLatestMessageId or signal
	)
	local flag = signalState ~= nil and signalState == signalState3
	local reportLatestUsername = props.reportLatestUsername
	React.useEffect(function()
		if FFlagExpChatLatestUsernameWithoutRender then
			return
		end
		if reportLatestUsername == nil or not flag then
			return
		end
		reportLatestUsername(ref.current)
		return function()
			reportLatestUsername(nil)
		end
	end, { flag, reportLatestUsername })

	local translateToggle
	if FFlagTCWTranslationSupport then
		translateToggle = useTranslateToggle(signalState2, signalState, props.isTranslationSettingEnabled == true)
	end
	local isOffered = translateToggle ~= nil and translateToggle.isOffered
	local shouldShowTranslation = translateToggle ~= nil and translateToggle.shouldShowTranslation

	local result = React.useMemo(function()
		if signalState2 and signalState2.presetId and signalState2.presetId ~= "" then
			return formatInlineIcon(
				IconName.LightningBolt,
				getPresetBoltIconAttributes(tokens.Typography.BodyLarge.FontSize) -- inferred equivalent call
			)
		end
		return ""
	end, { signalState2, tokens })

	local result2 = React.useMemo(function()
		if signalState2 and signalState2.iconName and signalState2.iconName ~= "" then
			return formatInlineIcon(signalState2.iconName, {
				weight = "600",
				size = builderIconSize(tokens.Typography.BodyLarge.FontSize), -- inferred equivalent call
			})
		end
		return ""
	end, { signalState2, tokens })

	local text2 = React.useMemo(function()
		if not signalState2 then
			return ""
		end

		local v
		if FFlagTCWTranslationSupport then
			v = resolveDisplayText(signalState2, isOffered and shouldShowTranslation)
		else
			v = signalState2.content
		end
		local prefixText = signalState2.prefixText or ""
		if signalState2.messageType == "user" then
			local text2 = isOffered and "     " or ""
			local v2 = result
			if v2 ~= "" then
				return `{prefixText} {text2}{v} {v2}`
			end
			return `{prefixText} {text2}{v}`
		elseif signalState2.messageType == "system-roblox" then
			return v
		end
		if result2 ~= "" then
			return text .. result2 .. " " .. v .. "</font>"
		end
		return text .. v .. "</font>"
	end, { signalState2, result, result2, text, shouldShowTranslation, isOffered })

	local flag2 = signalState2 ~= nil

	local onToggle = React.useCallback(function()
		fn(not stableSignal())
	end, { stableSignal, fn })

	local fontStyle = React.useMemo(function()
		return if props.fontFace then { Font = props.fontFace } else nil
	end, { props.fontFace or false })

	local prefixText = signalState2 and signalState2.prefixText or ""
	local flag3 = props.selectableRows == true
		and signalState2 ~= nil
		and signalState2.messageType == "user"
		and prefixText ~= ""
	local flag4 = props.selectableRows == true and not flag3

	local fontFace = props.fontFace
	if fontFace == nil then
		local font = tokens.Typography.BodyLarge.Font
		if typeof(font) == "Font" then
			fontFace = font
		elseif typeof(font) == "EnumItem" then
			fontFace = Font.fromEnum(font)
		end
	end

	local label = React.createElement(Foundation.Text, {
		tag = "size-full-0 auto-y text-body-large text-wrap text-align-x-left text-align-y-top content-emphasis",
		Text = text2,
		RichText = true,

		fontStyle = fontStyle,
		LayoutOrder = 1,
	})

	local children = {
		rewriteToggle = React.createElement(RewriteToggle, {
			messageBinding = messageBinding,
			showOriginal = showOriginal,
			onToggle = onToggle,
			LayoutOrder = 2,
		}),
	}

	if FFlagExpChatLazyMountRewriteToggle and (signalState2 == nil or signalState2.wasRewritten ~= true) then
		children.rewriteToggle = nil
		children.rewriteToggleSpacer = React.createElement("Frame", {
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(0, 0),
			LayoutOrder = 2,
		})
	end

	local v2 = isOffered and translateToggle ~= nil
	if flag3 or v2 then
		children.messageRow = React.createElement("Frame", {
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			LayoutOrder = 1,
		}, {
			label = label,
			usernameSelection = if flag3
				then React.createElement(SelectableUsername, {
					prefixText = prefixText,
					fontFace = fontFace,
					textSize = tokens.Typography.BodyLarge.FontSize,
					selectionCursor = props.selectionCursor,
					buttonRef = buttonRef,
				})
				else nil,

			translateHit = if v2
				then React.createElement(TranslateHitOverlay, {
					prefixText = prefixText,
					fontFace = fontFace,
					textSize = tokens.Typography.BodyLarge.FontSize,
					onActivated = translateToggle.onToggle,
				})
				else nil,
		})
	else
		children.label = label
	end

	return React.createElement(
		Foundation.View,
		{
			tag = "col gap-xsmall size-full-0 auto-y",
			backgroundStyle = { Color3 = Color3.new(0, 0, 0), Transparency = 1 },
			LayoutOrder = layoutOrder,
			Visible = flag2,
			onActivated = if flag4 then noop else nil,
			stateLayer = if flag4 then v else nil,
			selection = if flag4 then { Selectable = flag2, SelectionImageObject = props.selectionCursor } else nil,
		},
		children
	)
end

return React.memo(TextLineEntry)