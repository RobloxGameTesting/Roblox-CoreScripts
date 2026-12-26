local parent = script.Parent.Parent
local parent2 = parent.Parent
local React = require(parent2.React)
local Foundation = require(parent2.Foundation)

local View = Foundation.View
local Text = Foundation.Text
local Dropdown = Foundation.Dropdown
local TextArea = Foundation.TextArea
local Checkbox = Foundation.Checkbox
local InputSize = Foundation.Enums.InputSize
local InputVariant = Foundation.Enums.InputVariant

local function PlayerSupportFields(props)
	local tokens = Foundation.Hooks.useTokens()
	local labels = props.labels

	return React.createElement(
		View,
		{ tag = "col gap-medium size-full-0 auto-y", LayoutOrder = 1 },
		{
			CategorySection = React.createElement(
				View,
				{ tag = "col gap-small size-full-0 auto-y", LayoutOrder = 1 },
				{
					Label = React.createElement(Text, {
						Text = labels.CategoryLabel,
						tag = "size-0 auto-xy text-title-medium text-wrap text-align-x-left text-align-y-top",
						textStyle = tokens.Color.Content.Emphasis,
						LayoutOrder = 1,
					}),
					DropdownBorder = React.createElement(View, {
						Size = UDim2.new(1, -tokens.Stroke.Standard * 2, 0, 0),
						Position = UDim2.new(0, tokens.Stroke.Standard, 0, 0),
						tag = "auto-y radius-medium",
						stroke = {
							Color = tokens.Color.Stroke.Default.Color3,
							Thickness = tokens.Stroke.Standard,
							Transparency = tokens.Color.Stroke.Default.Transparency,
						},
						cornerRadius = UDim.new(0, tokens.Radius.Medium),
						LayoutOrder = 2,
					}, {
						Dropdown = React.createElement(Dropdown.Root, {
							label = "",
							value = if props.category ~= "" then props.category else nil,
							placeholder = labels.CategoryPlaceholder,
							items = props.categoryOptions,
							size = InputSize.Medium,
							variant = InputVariant.Utility,
							width = UDim.new(1, 0),
							onItemChanged = function(p)
								props.setCategory(tostring(p))
							end,
						}),
					}),
				}
			),
			Description = React.createElement(View, {
				tag = "col gap-small size-full-0 auto-y",
				GroupTransparency = if props.category == "" then 0.75 else 0,
				LayoutOrder = 2,
			}, {
				Label = React.createElement(Text, {
					Text = labels.DescriptionLabel,
					tag = "size-0 auto-xy text-title-medium text-wrap text-align-x-left text-align-y-top",
					textStyle = tokens.Color.Content.Emphasis,
					LayoutOrder = 1,
				}),
				InputBorderSlot = React.createElement(
					View,
					{ tag = "size-full-0 auto-y", LayoutOrder = 2 },
					{
						InputBorder = React.createElement(View, {
							Size = UDim2.new(1, -tokens.Stroke.Standard * 2, 0, 0),
							Position = UDim2.new(0, tokens.Stroke.Standard, 0, 0),
							tag = "auto-y radius-medium",
							stroke = {
								Color = tokens.Color.Stroke.Default.Color3,
								Thickness = tokens.Stroke.Standard,
								Transparency = tokens.Color.Stroke.Default.Transparency,
							},
							cornerRadius = UDim.new(0, tokens.Radius.Medium),
						}, {
							Input = React.createElement(TextArea, {
								text = props.description,
								onChanged = props.setDescription,
								placeholder = props.descriptionPlaceholder,
								label = "",
								hint = "",

								width = UDim.new(1, 0),
								variant = InputVariant.Utility,
								numLines = 4,
								size = InputSize.Medium,
								isDisabled = props.category == "",
							}),
						}),
					}
				),
				Hint = React.createElement(Text, {
					Text = labels.DescriptionHint,
					tag = "size-full-0 auto-y text-caption-small text-wrap text-align-x-left text-align-y-top",
					textStyle = tokens.Color.Content.Emphasis,
					LayoutOrder = 3,
				}),
			}),
			CapturesSection = if props.captureSection
				then React.createElement(
					View,
					{ tag = "size-full-0 auto-y", LayoutOrder = 3 },
					{ Content = props.captureSection }
				)
				else nil,

			ShareCheckboxRow = if props.hideShareUserId
				then nil
				else React.createElement(View, {
					tag = "col gap-xsmall size-full-0 auto-y",
					LayoutOrder = if props.captureSection then 4 else 3,
				}, {
					Checkbox = React.createElement(Checkbox, {
						label =
							if props.forceShareUserId then labels.ShareUserIdLabelRequired else labels.ShareUserIdLabel,
						isChecked = props.shareUserId,
						isDisabled = props.forceShareUserId,
						onActivated = props.setShareUserId,
						size = InputSize.Medium,
						LayoutOrder = 1,
					}),
					HintRow = React.createElement(View, {
						tag = "size-full-0 auto-y",
						padding = { left = UDim.new(0, tokens.Size.Size_600 + tokens.Gap.Medium) },
						LayoutOrder = 2,
					}, {
						Hint = React.createElement(Text, {
							Text = labels.ShareUserIdHint,
							tag = "size-full-0 auto-y text-body-medium text-wrap text-align-x-left content-muted",
						}),
					}),
				}),
			AllowCreatorReplyRow = if props.setAllowCreatorReply
				then React.createElement(View, {
					tag = "size-full-0 auto-y",
					LayoutOrder = if props.captureSection then 5 else 4,
				}, {
					Checkbox = React.createElement(Checkbox, {
						label = labels.AllowCreatorReplyLabel or "",
						isChecked = props.allowCreatorReply ~= false,
						onActivated = props.setAllowCreatorReply,
						size = InputSize.Medium,
					}),
				})
				else nil,
		}
	)
end

return PlayerSupportFields