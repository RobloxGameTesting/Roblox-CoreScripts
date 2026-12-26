local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)
local useLocalization = require(parent.Localization).Hooks.useLocalization
local LocalizationStrings = require(BuildExperience.LocalizationStrings)
local ChatCardPriority = require(script.Parent.ChatCardEmphasis.ChatCardPriority)
local useChatCardEmphasis = require(script.Parent.ChatCardEmphasis.useChatCardEmphasis)

local FFlagBuildExperiencePlaytestCardPublishCta = require(BuildExperience.Flags.FFlagBuildExperiencePlaytestCardPublishCta)

local Button = Foundation.Button
local IconName = Foundation.Enums.IconName
local Text = Foundation.Text
local View = Foundation.View

local ButtonVariant = Foundation.Enums.ButtonVariant
local FillBehavior = Foundation.Enums.FillBehavior
local InputSize = Foundation.Enums.InputSize

local function PlaytestCompletedCard(props)
	local localization = useLocalization({
		description = LocalizationStrings.CHAT_COMPLETED_GAME_CREATION_DESCRIPTION,
		playtest = LocalizationStrings.CHAT_PLAYTEST,
		publish = if FFlagBuildExperiencePlaytestCardPublishCta then LocalizationStrings.BUILD_MENU_PUBLISH else nil,
		title = LocalizationStrings.CHAT_COMPLETED_GAME_CREATION_TITLE,
	})
	local isLoading = props.isLoading == true
	local isPlaytestDisabled = props.isPlaytestDisabled == true
	local chatCardEmphasis = useChatCardEmphasis(if isPlaytestDisabled then nil else ChatCardPriority.PlaytestCompleted)
	local onPublish = props.onPublish

	local actions
	if FFlagBuildExperiencePlaytestCardPublishCta and onPublish ~= nil then
		actions = React.createElement(
			View,
			{ LayoutOrder = 3, tag = "row gap-small size-full-0 auto-y", testId = "playtest-completed-card-actions" },
			{
				Playtest = React.createElement(Button, {
					LayoutOrder = 1,
					text = localization.playtest,
					icon = IconName.PlaySmall,
					size = InputSize.Small,
					variant = if chatCardEmphasis == false then ButtonVariant.SoftEmphasis else ButtonVariant.Emphasis,
					fillBehavior = FillBehavior.Fill,
					isLoading = isLoading,
					isDisabled = isPlaytestDisabled,
					onActivated = props.onPlaytest,
					testId = "playtest-completed-card-playtest-button",
				}),
				Publish = React.createElement(Button, {
					LayoutOrder = 2,
					text = localization.publish,
					size = InputSize.Small,
					variant = ButtonVariant.Standard,
					fillBehavior = FillBehavior.Fill,
					isDisabled = props.isPublishDisabled == true,
					onActivated = onPublish,
					testId = "playtest-completed-card-publish-button",
				}),
			}
		)
	else
		actions = React.createElement(Button, {
			LayoutOrder = 3,
			text = localization.playtest,
			icon = IconName.PlaySmall,
			size = InputSize.Small,
			variant = if chatCardEmphasis == false then ButtonVariant.SoftEmphasis else ButtonVariant.Emphasis,
			width = UDim.new(1, 0),
			isLoading = isLoading,
			isDisabled = isPlaytestDisabled,
			onActivated = props.onPlaytest,
			testId = "playtest-completed-card-playtest-button",
		})
	end

	return React.createElement(View, {
		LayoutOrder = props.LayoutOrder,
		testId = props.testId or "playtest-completed-card",
		tag = "col gap-medium size-full-0 auto-y padding-medium stroke-standard stroke-emphasis radius-medium clip",
	}, {
		Title = React.createElement(Text, {
			LayoutOrder = 1,
			Text = props.title or localization.title,
			tag = "size-full-0 auto-y text-title-medium text-wrap text-align-x-left content-emphasis",
		}),
		Description = React.createElement(Text, {
			LayoutOrder = 2,
			Text = props.description or localization.description,
			tag = "size-full-0 auto-y text-body-medium text-wrap text-align-x-left content-default",
		}),
		Actions = actions,
	})
end

return PlaytestCompletedCard