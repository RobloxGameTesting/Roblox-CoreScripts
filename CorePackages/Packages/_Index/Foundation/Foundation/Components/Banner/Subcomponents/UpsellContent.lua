local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local BuilderIcons = require(parent.BuilderIcons)
local React = require(parent.React)

local ButtonVariant = require(Foundation.Enums.ButtonVariant)
local InputSize = require(Foundation.Enums.InputSize)

local Icon = require(Foundation.Components.Icon)
local IconButton = require(Foundation.Components.IconButton)
local Text = require(Foundation.Components.Text)
local View = require(Foundation.Components.View)

local useTokens = require(Foundation.Providers.Style.useTokens)

local Thumbnail = require(script.Parent.Thumbnail)
local useUpsellContentVariants = require(script.Parent.useUpsellContentVariants)

local icon = BuilderIcons.Icon

local function UpsellContent(props)
	local tokens = useTokens()
	local upsellContentVariants = useUpsellContentVariants(tokens, props.density)
	local hasOnActivated = props.onActivated ~= nil

	return React.createElement(View, {
		tag = upsellContentVariants.container.tag,
		LayoutOrder = 1,
		testId = `{props.testId}--upsell-content`,
	}, {
		Thumbnail = if props.thumbnail
			then React.createElement(Thumbnail, {
				thumbnail = props.thumbnail,
				density = props.density,
				testId = props.testId,
				LayoutOrder = 1,
			})
			else nil,

		Content = React.createElement(View, {
			tag = upsellContentVariants.content.tag,
			LayoutOrder = 2,
			testId = `{props.testId}--upsell-content--body`,
		}, {
			Title = if props.title
				then React.createElement(Text, {
					Text = props.title,
					tag = upsellContentVariants.title.tag,
					LayoutOrder = 1,
					testId = `{props.testId}--title`,
				})
				else nil,

			Description = if props.description
				then React.createElement(Text, {
					Text = props.description,
					TextTruncate = Enum.TextTruncate.AtEnd,
					sizeConstraint = upsellContentVariants.description.sizeConstraint,
					tag = upsellContentVariants.description.tag,
					LayoutOrder = 2,
					testId = `{props.testId}--description`,
				})
				else nil,
		}),

		Chevron = if hasOnActivated
			then React.createElement(Icon, {
				name = icon.ChevronSmallRight,
				LayoutOrder = 3,
				testId = `{props.testId}--chevron`,
			})
			else nil,

		Close = if props.onClose and not hasOnActivated
			then React.createElement(IconButton, {
				onActivated = props.onClose,
				icon = icon.X,
				variant = ButtonVariant.Utility,
				size = InputSize.Small,
				isCircular = true,
				LayoutOrder = 4,
				testId = `{props.testId}--close`,
			})
			else nil,
	})
end

return UpsellContent