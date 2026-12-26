local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local BuilderIcons = require(parent.BuilderIcons)
local React = require(parent.React)

local Badge = require(Foundation.Components.Badge)
local CardHeaderSize = require(Foundation.Enums.CardHeaderSize)
local Icon = require(Foundation.Components.Icon)
local InputSize = require(Foundation.Enums.InputSize)
local Text = require(Foundation.Components.Text)
local Types = require(Foundation.Components.Types)
local View = require(Foundation.Components.View)
local getSharedVariants = require(Foundation.Components.Button.getSharedVariants)
local useCardHeaderVariants = require(script.Parent.Parent.useCardHeaderVariants)
local useTokens = require(Foundation.Providers.Style.useTokens)

local function CardHeader(props)
	local tokens = useTokens()
	local badge = props.badge
	local hasTitle = props.eyebrow ~= nil and props.title ~= nil
	local flag = not hasTitle and props.description == nil and badge == nil
	local cardHeaderVariants = useCardHeaderVariants(tokens, props.headerSize, flag)
	local gap = cardHeaderVariants.titleRow.gap
	local name = if typeof(props.icon) == "table" then props.icon.name else props.icon
	local variant = if typeof(props.icon) == "table" then props.icon.variant else nil

	local y
	if props.descriptionLineClamp ~= nil then
		y = cardHeaderVariants.description.lineHeight * props.descriptionLineClamp
	end

	local text = React.createElement(View, {
		tag = cardHeaderVariants.headerText.tag,
		LayoutOrder = 1,
		testId = `{props.testId}--header-content`,
	}, {
		Badge = if badge
			then React.createElement(View, {
				tag = cardHeaderVariants.badge.tag,
				LayoutOrder = 1,
				testId = `{props.testId}--badge-container`,
			}, {
				Badge = React.createElement(Badge, {
					text = badge.text,
					icon = badge.icon,
					variant = badge.variant,
					size = cardHeaderVariants.badge.size,
					testId = `{props.testId}--badge`,
				}),
			})
			else nil,

		Eyebrow = if hasTitle
			then React.createElement(Text, {
				Text = props.eyebrow,
				tag = cardHeaderVariants.eyebrow.tag,
				LayoutOrder = 2,
				testId = `{props.testId}--eyebrow`,
			})
			else nil,

		TitleRow = if props.title ~= nil
			then React.createElement(View, {
				tag = cardHeaderVariants.titleRow.tag,
				layout = if gap
					then {
						FillDirection = Enum.FillDirection.Horizontal,
						Padding = UDim.new(0, gap),
					}
					else nil,
				LayoutOrder = 3,

				testId = `{props.testId}--title-row`,
			}, {
				Icon = if name
					then React.createElement(Icon, {
						name = name,
						variant = variant,
						size = cardHeaderVariants.icon.size,
						LayoutOrder = 1,
						testId = `{props.testId}--icon`,
					})
					else nil,

				Title = if props.title
					then React.createElement(Text, {
						Text = props.title,
						tag = cardHeaderVariants.title.tag,
						LayoutOrder = 2,
						testId = `{props.testId}--title`,
					})
					else nil,
			})
			else nil,

		Description = if props.description
			then React.createElement(Text, {
				Text = props.description,
				TextTruncate = if y then Enum.TextTruncate.AtEnd else nil,
				sizeConstraint = if y then { MaxSize = Vector2.new(math.huge, y) } else nil,

				tag = cardHeaderVariants.description.tag,
				LayoutOrder = 4,
				testId = `{props.testId}--description`,
			})
			else nil,
	})

	local sharedVariants = getSharedVariants(tokens)
	local height = sharedVariants.sizes[InputSize.Small].container.height

	return React.createElement(View, {
		tag = cardHeaderVariants.header.tag,
		sizeConstraint = { MinSize = Vector2.new(0, height) },
		LayoutOrder = 1,
		testId = `{props.testId}--header`,
	}, {
		Text = text,
		Actions = props.actions,
	})
end

return CardHeader