local MomentsCreation = script:FindFirstAncestor("MomentsCreation")
local parent = MomentsCreation.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)

local Dialog = Foundation.Dialog
local RadioGroup = Foundation.RadioGroup
local Text = Foundation.Text
local View = Foundation.View

local useCreationFlowStrings = require(MomentsCreation.Hooks.useCreationFlowStrings)

local function GenerateTextOptionsDialog(props)
	local creationFlowStrings = useCreationFlowStrings()
	local state, onValueChanged = React.useState("hype")

	local onActivated = React.useCallback(function()
		local state2 = if props.showTone then state else nil
		props.onSelect(state2)
	end, { props.showTone, state, props.onSelect })

	local children = {
		Layout = React.createElement(
			View,
			{ tag = "col gap-medium size-full-0 auto-y" },
			{
				TonePanel = if props.showTone
					then React.createElement(
						View,
						{ tag = "col gap-small size-full-0 auto-y", LayoutOrder = 1 },
						{
							Heading = React.createElement(Text, {
								Text = creationFlowStrings.ToneHeading,
								tag = "auto-xy text-title-medium content-default",
								LayoutOrder = 1,
							}),
							Radios = React.createElement(RadioGroup.Root, {
								value = state,
								onValueChanged = onValueChanged,
								LayoutOrder = 2,
							}, {
								Hype = React.createElement(RadioGroup.Item, {
									value = "hype",
									label = creationFlowStrings.ToneHype,
									LayoutOrder = 1,
								}),
								Neutral = React.createElement(RadioGroup.Item, {
									value = "neutral",
									label = creationFlowStrings.ToneNeutral,
									LayoutOrder = 2,
								}),
								Cinematic = React.createElement(RadioGroup.Item, {
									value = "cinematic",
									label = creationFlowStrings.ToneCinematic,
									LayoutOrder = 3,
								}),
								Funny = React.createElement(RadioGroup.Item, {
									value = "funny",
									label = creationFlowStrings.ToneFunny,
									LayoutOrder = 4,
								}),
							}),
						}
					)
					else nil,
			}
		),
	}

	return React.createElement(Dialog.Root, {
		disablePortal = false,
		hasBackdrop = true,
		onClose = props.onCancel,
		size = Foundation.Enums.DialogSize.Medium,
	}, {
		DialogTitle = React.createElement(Dialog.Title, {
			text = creationFlowStrings.GenerateTextOptionsTitle,
			LayoutOrder = 1,
		}),
		DialogContent = React.createElement(
			Dialog.Content,
			{ LayoutOrder = 2 },
			children
		),
		DialogActions = React.createElement(Dialog.Actions, {
			LayoutOrder = 3,

			actions = {
				{
					text = creationFlowStrings.GenerateTextCta,
					variant = Foundation.Enums.ButtonVariant.Emphasis,
					onActivated = onActivated,
				},
				{
					text = creationFlowStrings.GeneralCtaCancel,
					variant = Foundation.Enums.ButtonVariant.Standard,
					onActivated = props.onCancel,
				},
			},
		}),
	})
end

return GenerateTextOptionsDialog