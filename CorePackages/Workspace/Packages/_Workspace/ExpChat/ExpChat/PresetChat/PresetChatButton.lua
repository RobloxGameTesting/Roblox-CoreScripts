local HttpService = game:GetService("HttpService")

local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent
local Foundation = require(parent.Foundation)
local React = require(parent.React)
local ExpChatShared = require(parent.ExpChatShared)
local SignalsReact = require(parent.SignalsReact)

local Config = require(ExpChat.Config)
local Constants = require(ExpChat.PresetChat.Constants)
local GetPresetChatStore = require(ExpChat.Stores.GetPresetChatStore)
local GetChatTooltipStore = require(ExpChat.Stores.GetChatTooltipStore)
local Localization = require(ExpChat.Localization)
local PresetChatTooltip = require(script.Parent.PresetChatTooltip)
local hasPresetEmoji = require(script.Parent.hasPresetEmoji)
local setIsPresetTrayOpen = require(script.Parent.Thunks.setIsPresetTrayOpen)
local FFlagExpChatUseUnifiedTooltipStore = ExpChatShared.Flags.FFlagExpChatUseUnifiedTooltipStore
local FFlagExpChatCenterMobilePresetButton = require(ExpChat.Flags.FFlagExpChatCenterMobilePresetButton)
local FFlagExpChatPresetFullWidthButtonFixes = require(ExpChat.Flags.FFlagExpChatPresetFullWidthButtonFixes)
local FFlagExpChatPresetEntryPointClickAction = require(ExpChat.Flags.FFlagExpChatPresetEntryPointClickAction)

local FFlagExpChatPresetChatCircleFaceEmojiEntryPointRolloutEnabled = require(ExpChat.Flags.FFlagExpChatPresetChatCircleFaceEmojiEntryPointRolloutEnabled)

local ExpChatPresetChatEmojiTabExperimentation = require(parent.SocialExperiments).ExpChatPresetChatEmojiTabExperimentation

local function PresetChatButton(props)
	local ref = React.useRef(false)

	local ref2 = if FFlagExpChatPresetFullWidthButtonFixes then React.useRef(nil) else nil
	local ref3 = if FFlagExpChatPresetFullWidthButtonFixes then React.useRef(nil) else nil
	local ref4 = if props.fullWidth then ref3 else ref2

	local localization = Localization.useLocalization({ sendQuickWords = "CoreScripts.TextChat.Action.SendQuickWords" })

	local presetChatStore = GetPresetChatStore(false)
	local signalState = SignalsReact.useSignalState(presetChatStore.getIsTrayOpen)

	local v = false
	if FFlagExpChatPresetChatCircleFaceEmojiEntryPointRolloutEnabled then
		local signalState2 = SignalsReact.useSignalState(presetChatStore.getCategoryGroups)
		v = React.useMemo(function()
			return hasPresetEmoji(signalState2)
		end, { signalState2 })
	elseif ExpChatPresetChatEmojiTabExperimentation.isExperimentEnabled then
		v = ExpChatPresetChatEmojiTabExperimentation.getIsEmojiIconEnabled()
	end

	local onActivated = React.useCallback(function()
		if FFlagExpChatUseUnifiedTooltipStore then
			local chatTooltipStore = GetChatTooltipStore(false)
			if not ref.current then
				ref.current = true
				chatTooltipStore.reportImpression("PresetChatTooltip")
			end
			chatTooltipStore.setIsDismissed("PresetChatTooltip", true)
		end
		local isTrayOpen = presetChatStore.getIsTrayOpen(false)
		setIsPresetTrayOpen(presetChatStore, not isTrayOpen)
		ExpChatShared.Analytics:TelemetryLogEvent(
			ExpChatShared.Analytics.ExpChatPresetActionConfig,
			{
				event_type = Constants.Analytics.EventTypes.Click,
				component = Constants.Analytics.Components.PresetEntryPointButton,
				extra_json = if FFlagExpChatPresetEntryPointClickAction
					then HttpService:JSONEncode({
						click_action = if isTrayOpen
							then Constants.Analytics.ClickActions.Close
							else Constants.Analytics.ClickActions.Open,
					})
					else nil,
			},
			ExpChatShared.Analytics.DefaultStandardizedFields
		)
	end, { presetChatStore })

	local children
	if props.fullWidth then
		children = React.createElement(Foundation.Button, {
			fillBehavior = Foundation.Enums.FillBehavior.Fit,
			onActivated = onActivated,
			text = localization.sendQuickWords,
			variant = Foundation.Enums.ButtonVariant.Standard,
			width = UDim.new(1, 0),
			ref = if FFlagExpChatPresetFullWidthButtonFixes then ref4 else nil,
			testId = "--social-exp-chat-button-send-quick-words",
		})
	else
		children = React.createElement(Foundation.IconButton, {
			icon = {
				name = if v then Config.PresetChat.EmojiIcon else Config.PresetChat.Icon,
				variant = if signalState then Config.PresetChat.IconVariantActive else Config.PresetChat.IconVariant,
			},
			variant = Foundation.Enums.ButtonVariant.Standard,
			size = if props.size ~= nil then props.size else Foundation.Enums.InputSize.Small,
			isCircular = props.isCircular == nil or props.isCircular,
			isDisabled = false,
			onActivated = onActivated,
			ref = if FFlagExpChatPresetFullWidthButtonFixes then ref4 else nil,
			testId = "--social-exp-chat-iconbutton-quick-words",
		})
	end

	local children2 = React.createElement(PresetChatTooltip, {
		targetTextChannel = props.targetTextChannel,
		anchorRef = if FFlagExpChatPresetFullWidthButtonFixes then ref4 else nil,
	}, children)

	if FFlagExpChatCenterMobilePresetButton and props.addTopPadding ~= nil then
		return React.createElement(Foundation.View, {
			tag = {
				["size-full-0 auto-y"] = FFlagExpChatPresetFullWidthButtonFixes and props.fullWidth == true,
				["auto-xy"] = not (FFlagExpChatPresetFullWidthButtonFixes and props.fullWidth == true),
			},
			padding = {
				top = UDim.new(0, if props.addTopPadding then 8 else 0),
				bottom = UDim.new(0, 1),
			},
		}, children2)
	end

	return children2
end

return React.memo(PresetChatButton)