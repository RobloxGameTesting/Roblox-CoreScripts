local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local FFlagBuildExperienceInGameShell = require(parent.SharedFlags).FFlagBuildExperienceInGameShell
local FFlagBuildExperienceInGameShellComposer = require(parent.SharedFlags).FFlagBuildExperienceInGameShellComposer
local Foundation = require(parent.Foundation)
local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)
local useLocalization = require(parent.Localization).Hooks.useLocalization
local LocalizationStrings = require(BuildExperience.LocalizationStrings)

local GetAssistantBuildStore = require(BuildExperience.Stores.GetAssistantBuildStore)
local GetPlayButtonStore = require(BuildExperience.Stores.GetPlayButtonStore)

local EducationalTooltip = Foundation.EducationalTooltip
local IconButton = Foundation.IconButton
local IconName = Foundation.Enums.IconName
local InputSize = Foundation.Enums.InputSize
local PopoverAlign = Foundation.Enums.PopoverAlign
local PopoverSide = Foundation.Enums.PopoverSide
local View = Foundation.View

local function AssistantBuild(props)
	local localization = useLocalization({
		disabledTitle = LocalizationStrings.CHAT_ASSISTANT_DISABLED,
		portraitRequired = LocalizationStrings.CHAT_PORTRAIT_REQUIRED,
	})
	local assistantBuildStore = GetAssistantBuildStore()
	local playButtonStore = GetPlayButtonStore()
	local isDisabled = SignalsReact.useSignalState(assistantBuildStore.getIsDisabled)
	local isOpen = SignalsReact.useSignalState(assistantBuildStore.getIsDisabledTooltipOpen)

	local signalState
	if FFlagBuildExperienceInGameShell then
		signalState = SignalsReact.useSignalState(assistantBuildStore.getIsOverlayVisible)
	end

	local callback = React.useCallback(function()
		if isDisabled then
			assistantBuildStore.setIsDisabledTooltipOpen(not isOpen)
		else
			assistantBuildStore.setIsDisabledTooltipOpen(false)
			playButtonStore.setIsActive(true)
		end
	end, { assistantBuildStore, isDisabled, isOpen, playButtonStore })
	local onPressedOutside = React.useCallback(function()
		assistantBuildStore.setIsDisabledTooltipOpen(false)
	end, { assistantBuildStore })

	React.useEffect(function()
		if isDisabled then
			playButtonStore.setIsActive(false)
		else
			assistantBuildStore.setIsDisabledTooltipOpen(false)
		end
	end, { assistantBuildStore, isDisabled, playButtonStore })

	local createElement = React.createElement
	local icon

	if FFlagBuildExperienceInGameShellComposer then
		icon = {
			name = IconName.Nebula,
			variant = if signalState then Foundation.Enums.IconVariant.Filled else Foundation.Enums.IconVariant.Regular,
		}
	elseif FFlagBuildExperienceInGameShell then
		if signalState then
			icon = IconName.TwoArrowsFromCenter
		else
			icon = IconName.TwoArrowsToCenter
		end
	else
		icon = IconName.Nebula
	end

	local props2 = {
		icon = icon,
		variant = props.variant,
		size = InputSize.Medium,
		isCircular = true,
		isDisabled = isDisabled,
		onActivated = if FFlagBuildExperienceInGameShell then assistantBuildStore.activate else callback, testId = "build-header-play-button",
	}

	local button = createElement(IconButton, props2)

	local button2 = React.createElement(View, {
		onActivated = if FFlagBuildExperienceInGameShell then assistantBuildStore.activate else callback,
		tag = "auto-xy",
		testId = "build-header-play-button-disabled",
	}, { Button = button })

	return React.createElement(View, {
		LayoutOrder = props.layoutOrder,
		tag = "auto-xy",
		testId = props.testId or "assistant-build",
	}, {
		Tooltip = if isDisabled
			then React.createElement(EducationalTooltip, {
				align = PopoverAlign.Start,
				isOpen = isOpen,
				onPressedOutside = onPressedOutside,
				side = PopoverSide.Bottom,
				text = localization.portraitRequired,
				testId = "build-assistant-disabled-tooltip",
				title = localization.disabledTitle,
			}, { Button = button2 })
			else nil,

		Button = if not isDisabled then button else nil,
	})
end

return React.memo(AssistantBuild)