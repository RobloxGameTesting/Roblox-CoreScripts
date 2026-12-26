local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent
local FFlagBuildExperienceComposerDictation = require(BuildExperience.Flags.FFlagBuildExperienceComposerDictation)

local Foundation = require(parent.Foundation)
local React = require(parent.React)

local FFlagBuildExperienceInGameShellComposerRoundButtons = require(BuildExperience.Flags.FFlagBuildExperienceInGameShellComposerRoundButtons)
local PromptQueuePanel = require(BuildExperience.Components.Chat.PromptQueuePanel)
local PromptQueueUiTypes = require(BuildExperience.PromptQueue.PromptQueueUiTypes)

local Chip = Foundation.Chip
local IconButton = Foundation.IconButton
local Text = Foundation.Text
local View = Foundation.View

local ButtonVariant = Foundation.Enums.ButtonVariant
local ChipSize = Foundation.Enums.ChipSize
local ChipVariant = Foundation.Enums.ChipVariant
local IconName = Foundation.Enums.IconName
local InputSize = Foundation.Enums.InputSize
local StateLayerAffordance = Foundation.Enums.StateLayerAffordance

local function noop() end

local function InGameBuildShellComposer(props)
	local text = if props.draftText ~= nil then string.gsub(props.draftText, "%s+", " ") else ""
	local contentdefault = string.match(text, "%S") ~= nil
	local attachmentCount = props.attachmentCount or 0
	local testIdPrefix = props.testIdPrefix

	return React.createElement(View, {
		tag = "col align-x-center gap-small size-full-0 auto-y",
		testId = `{testIdPrefix}-composer-container`,
	}, {
		PromptQueue = if props.promptQueue ~= nil and (#props.promptQueue.items > 0 or props.promptQueue.isDispatching == true)
			then React.createElement(PromptQueuePanel, {
				LayoutOrder = 0,
				opensUpward = true,
				promptQueue = props.promptQueue,
			})
			else nil,

		AttachmentCount = if attachmentCount > 0
			then React.createElement(Chip, {
				LayoutOrder = 1,
				leading = IconName.Image,
				onActivated = props.onActivated,
				size = ChipSize.Small,
				text = props.attachmentCountText or "",
				variant = ChipVariant.Standard,
				testId = `{testIdPrefix}-attachment-count`,
			})
			else nil,

		Composer = React.createElement(View, {
			LayoutOrder = 2,
			onActivated = props.onActivated,

			stateLayer = { affordance = StateLayerAffordance.None },
			tag = {
				["row align-y-center gap-xsmall size-full-0 auto-y stroke-default radius-circle bg-shift-100"] = true,
				["padding-small"] = FFlagBuildExperienceInGameShellComposerRoundButtons,
				["padding-xsmall"] = not FFlagBuildExperienceInGameShellComposerRoundButtons,
			},
			testId = `{testIdPrefix}-composer`,
		}, {
			Add = React.createElement(IconButton, {
				LayoutOrder = 1,
				icon = if FFlagBuildExperienceInGameShellComposerRoundButtons
					then IconName.PlusSmall
					else IconName.PlusLarge,
				isCircular = if FFlagBuildExperienceInGameShellComposerRoundButtons then true else nil,
				onActivated = props.onActivated,
				size = InputSize.Small,
				testId = `{testIdPrefix}-composer-add`,
				variant = if FFlagBuildExperienceInGameShellComposerRoundButtons
					then ButtonVariant.Standard
					else ButtonVariant.Utility,
			}),
			Draft = React.createElement(Text, {
				LayoutOrder = 2,
				Text = if contentdefault then text else props.placeholder,
				tag = {
					["fill auto-y text-body-large text-align-x-left text-truncate-end"] = true,
					["content-default"] = contentdefault,
					["content-muted"] = not contentdefault,
				},
				testId = `{testIdPrefix}-composer-draft`,
			}),
			Select = if props.showAttachTools ~= false
				then React.createElement(IconButton, {
					LayoutOrder = 3,
					icon = IconName.CursorStars,
					isCircular = if FFlagBuildExperienceInGameShellComposerRoundButtons then true else nil,
					isDisabled = props.isAttachingDisabled,
					onActivated = props.onSelectionActivated or noop,
					size = InputSize.Small,
					testId = `{testIdPrefix}-select`,
					variant = ButtonVariant.Utility,
				})
				else nil,

			Capture = if props.showAttachTools ~= false
				then React.createElement(IconButton, {
					LayoutOrder = 4,
					icon = IconName.FrameCameraCenter,
					isCircular = if FFlagBuildExperienceInGameShellComposerRoundButtons then true else nil,
					isDisabled = props.isAttachingDisabled,
					onActivated = props.onCaptureActivated or noop,
					size = InputSize.Small,
					testId = `{testIdPrefix}-capture`,
					variant = ButtonVariant.Utility,
				})
				else nil,

			Dictation = if FFlagBuildExperienceComposerDictation and props.onDictationActivated ~= nil
				then React.createElement(IconButton, {
					LayoutOrder = 5,
					icon = IconName.Microphone,
					isCircular = if FFlagBuildExperienceInGameShellComposerRoundButtons then true else nil,
					isDisabled = props.isAttachingDisabled,
					onActivated = props.onDictationActivated,
					size = InputSize.Small,
					testId = `{testIdPrefix}-dictation`,
					variant = ButtonVariant.Utility,
				})
				else nil,
		}),
	})
end

return InGameBuildShellComposer