local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)

local ChatCardPriority = require(script.Parent.ChatCardEmphasis.ChatCardPriority)
local useChatCardEmphasis = require(script.Parent.ChatCardEmphasis.useChatCardEmphasis)

local Button = Foundation.Button
local Text = Foundation.Text
local View = Foundation.View

local ButtonVariant = Foundation.Enums.ButtonVariant
local FillBehavior = Foundation.Enums.FillBehavior
local InputSize = Foundation.Enums.InputSize

local function BuyMoreRobuxCard(props)
	local chatCardEmphasis = useChatCardEmphasis(ChatCardPriority.BuyMoreRobux)

	local title = React.createElement(Text, {
		LayoutOrder = 1,
		Text = props.title,
		tag = "size-full-0 auto-y text-title-medium text-wrap text-align-x-left content-emphasis",
	})
	local description = React.createElement(Text, {
		LayoutOrder = 2,
		Text = props.description,
		tag = "size-full-0 auto-y text-body-medium text-wrap text-align-x-left content-emphasis",
	})

	return React.createElement(View, {
		LayoutOrder = props.LayoutOrder,
		tag = "col size-full-0 auto-y padding-large stroke-standard stroke-default radius-large gap-large",
		testId = "BuyMoreRobuxCard",
	}, {
		Copy = React.createElement(
			View,
			{ LayoutOrder = 1, tag = "col gap-xxsmall size-full-0 auto-y" },
			{
				Title = title,
				Description = description,
			}
		),
		Actions = React.createElement(
			View,
			{ LayoutOrder = 2, tag = "row gap-small size-full-0 auto-y" },
			{
				PrimaryAction = React.createElement(Button, {
					LayoutOrder = 1,
					text = props.primaryActionText,
					size = InputSize.Small,
					variant = if chatCardEmphasis == false then ButtonVariant.SoftEmphasis else ButtonVariant.Emphasis,
					fillBehavior = FillBehavior.Fill,
					onActivated = props.onPrimaryAction,
					testId = "BuyMoreRobuxCard.PrimaryAction",
				}),
				SecondaryAction = React.createElement(Button, {
					LayoutOrder = 2,
					text = props.secondaryActionText,
					size = InputSize.Small,
					variant = ButtonVariant.Standard,
					fillBehavior = FillBehavior.Fill,
					onActivated = props.onSecondaryAction,
					testId = "BuyMoreRobuxCard.SecondaryAction",
				}),
			}
		),
	})
end

return BuyMoreRobuxCard