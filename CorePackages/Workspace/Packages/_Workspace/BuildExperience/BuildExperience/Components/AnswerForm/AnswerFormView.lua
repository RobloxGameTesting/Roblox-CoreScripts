local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent
local Foundation = require(parent.Foundation)
local React = require(parent.React)
local Composer = require(parent.AppBlox).Composer

local List = Foundation.List
local View = Foundation.View
local Text = Foundation.Text
local Divider = Foundation.Divider
local IconButton = Foundation.IconButton

local function AnswerFormView(props)
	local tokens = Foundation.Hooks.useTokens()
	local isReadOnly = props.isReadOnly == true
	local isSubmitting = props.isSubmitting or isReadOnly
	local children = {}
	for layoutOrder, option in props.options do
		local trailing
		if props.isMultiSelect then
			trailing = React.createElement(Foundation.Checkbox, {
				label = "",
				isChecked = option.isSelected,
				isDisabled = isSubmitting,
				onActivated = option.onActivated,
				Selectable = false,
			})
		elseif option.isSelected then
			trailing = React.createElement(Foundation.Icon, {
				name = Foundation.Enums.IconName.Check,
				style = tokens.Color.Content.Emphasis,
				testId = `AnswerForm.OptionSelected.{option.id}`,
			})
		end

		local children2 = React.createElement(List.Item, {
			title = option.title,
			description = option.description,
			LayoutOrder = layoutOrder,
			testId = `AnswerForm.Option.{option.id}`,
			trailing = trailing,
		})

		children[option.id] = React.createElement(View, {
			LayoutOrder = layoutOrder,
			tag = "col size-full-0 auto-y radius-medium",
			onActivated = option.onActivated,
			isDisabled = isSubmitting,
			selection = { Selectable = not isSubmitting },
		}, {
			Item = React.createElement(
				View,
				{ LayoutOrder = 1, tag = "size-full-0 auto-y padding-x-large" },
				children2
			),
			Divider = React.createElement(Divider, {
				LayoutOrder = 2,
				testId = `AnswerForm.OptionDivider.{option.id}`,
			}),
		})
	end
	local button = React.createElement(IconButton, {
		LayoutOrder = 2,
		icon = Foundation.Enums.IconName.X,
		size = Foundation.Enums.InputSize.Small,
		variant = Foundation.Enums.ButtonVariant.Utility,
		isDisabled = isReadOnly,
		onActivated = props.onStop,
		testId = "AnswerForm.Close",
	})
	local input = React.createElement(Composer, {
		LayoutOrder = 1,
		label = "",
		text = props.customTextBinding or props.customText,
		placeholder = "",
		onChanged = props.onCustomChanged,
		isDisabled = isSubmitting,
		width = UDim.new(1, 0),
		maxLines = 5,
		size = Foundation.Enums.InputSize.Medium,
		variant = Foundation.Enums.InputVariant.Utility,
		testId = "AnswerForm.CustomInput",
	})
	local custom
	if props.isCustom then
		custom = React.createElement(View, {
			LayoutOrder = #props.options + 1,
			padding = {
				top = UDim.new(0, tokens.Size.Size_150),
				bottom = UDim.new(0, tokens.Size.Size_150),
			},
			tag = "size-full-0 auto-y",
			testId = "AnswerForm.CustomRow",
		}, { Input = input })
	else
		custom = React.createElement(View, {
			LayoutOrder = #props.options + 1,
			tag = "size-full-0 auto-y padding-large",
			onActivated = props.onCustomActivated,
			isDisabled = isSubmitting,
			testId = "AnswerForm.Custom",
		}, {
			Label = React.createElement(Text, {
				Text = props.customLabel,
				tag = "size-full-0 auto-y text-wrap text-align-x-left text-body-medium content-default",
			}),
		})
	end
	children.Custom = custom
	return React.createElement(View, {
		LayoutOrder = props.LayoutOrder,
		tag = "col size-full-0 auto-y stroke-standard stroke-default radius-large bg-surface-0",
		testId = "AnswerForm",
	}, {
		Header = React.createElement(
			View,
			{
				LayoutOrder = 1,
				testId = "AnswerForm.Header",
				tag = "row align-y-center gap-small size-full-0 auto-y padding-x-large padding-y-small",
			},
			{
				Title = React.createElement(Text, {
					LayoutOrder = 1,
					Text = props.title,
					tag = "fill auto-y text-title-medium text-wrap text-align-x-left content-emphasis",
				}),
				Close = React.createElement(View, {
					LayoutOrder = 2,

					Size = UDim2.fromOffset(tokens.Size.Size_600, tokens.Size.Size_800),
					testId = "AnswerForm.CloseSlot",
				}, {
					Button = React.createElement(View, {
						Size = UDim2.fromOffset(tokens.Size.Size_800, tokens.Size.Size_800),
						tag = "position-center-center anchor-center-center",
					}, { Button = button }),
				}),
			}
		),
		HeaderDivider = React.createElement(Divider, { LayoutOrder = 2 }),
		Body = React.createElement(
			View,
			{ LayoutOrder = 3, tag = "col size-full-0 auto-y", testId = "AnswerForm.Body" },
			{
				Options = React.createElement(List.Root, {
					LayoutOrder = 1,
					hasDivider = false,
					isContained = { isContained = false, hasMargin = false },
				}, children),
			}
		),
		Error = if props.errorText ~= nil
			then React.createElement(Text, {
				LayoutOrder = 4,
				Text = props.errorText,
				tag = "size-full-0 auto-y padding-x-large text-body-small text-wrap text-align-x-left content-alert",
				testId = "AnswerForm.Error",
			})
			else nil,

		FooterDivider = React.createElement(Divider, { LayoutOrder = 5 }),
		Footer = React.createElement(
			View,
			{ LayoutOrder = 6, testId = "AnswerForm.Actions", tag = "size-full-1600" },
			{
				Progress = React.createElement(Text, {
					Text = props.progressText,
					tag = "position-center-center anchor-center-center auto-xy text-body-medium content-default",
				}),
				Back = if props.showBack
					then React.createElement(IconButton, {
						icon = Foundation.Enums.IconName.ArrowLargeLeft,
						size = Foundation.Enums.InputSize.Small,
						variant = Foundation.Enums.ButtonVariant.Utility,
						isCircular = true,
						Position = UDim2.new(0, props.footerInset, 0.5, 0),
						AnchorPoint = Vector2.new(0, 0.5),
						isDisabled = props.isBackDisabled,
						onActivated = props.onBack,
						testId = "AnswerForm.Back",
					})
					else nil,

				Forward = if props.showForward
					then React.createElement(IconButton, {
						icon = {
							name = Foundation.Enums.IconName.ArrowMediumRight,
							variant = Foundation.Enums.IconVariant.Filled,
						},
						size = Foundation.Enums.InputSize.Small,
						variant = if props.isForwardDisabled
							then Foundation.Enums.ButtonVariant.Standard
							else Foundation.Enums.ButtonVariant.Emphasis,
						isCircular = true,
						Position = UDim2.new(1, -props.footerInset, 0.5, 0),
						AnchorPoint = Vector2.new(1, 0.5),
						isDisabled = props.isForwardDisabled,
						onActivated = props.onForward,
						testId = "AnswerForm.Forward",
					})
					else nil,
			}
		),
	})
end

return AnswerFormView