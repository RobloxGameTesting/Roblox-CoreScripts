local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local BuilderIcons = require(parent.BuilderIcons)
local React = require(parent.React)

local ChipSize = require(Foundation.Enums.ChipSize)
local Divider = require(Foundation.Components.Divider)
local Icon = require(Foundation.Components.Icon)
local Orientation = require(Foundation.Enums.Orientation)
local RatingValue = require(Foundation.Enums.RatingValue)
local Text = require(Foundation.Components.Text)
local Types = require(Foundation.Components.Types)
local View = require(Foundation.Components.View)
local useRatingVariants = require(script.Parent.useRatingVariants)
local useTokens = require(Foundation.Providers.Style.useTokens)
local withCommonProps = require(Foundation.Utility.withCommonProps)
local withDefaults = require(Foundation.Utility.withDefaults)

local icon = BuilderIcons.Icon
local IconVariant = BuilderIcons.IconVariant

local v = {
	size = ChipSize.Medium,
	value = RatingValue.None,
	Selectable = true,
	testId = "--foundation-rating",
}

local function Rating(p, ref)
	local result = withDefaults(p, v)
	local tokens = useTokens()
	local ratingVariants = useRatingVariants(tokens, result.size)

	local ref2 = React.useRef(nil)
	local ref3 = React.useRef(nil)

	local cursor = React.useMemo(function()
		local thicker = math.floor(tokens.Stroke.Thicker)
		return {
			radius = UDim.new(0, tokens.Radius.Circle),
			offset = thicker * 2,
			borderWidth = thicker,
		}
	end, { tokens })

	local isThumbUp = result.value == RatingValue.ThumbUp
	local isThumbDown = result.value == RatingValue.ThumbDown

	return React.createElement(
		View,
		withCommonProps(result, {
			tag = ratingVariants.container.tag,
			backgroundStyle = ratingVariants.container.backgroundStyle,
			ref = ref,
		}),
		{
			ThumbUp = React.createElement(View, {
				tag = ratingVariants.thumbUpSegment.tag,
				ref = ref2,
				LayoutOrder = 1,
				onActivated = result.onThumbUp,
				cursor = cursor,
				selection = {
					Selectable = result.Selectable,
					NextSelectionUp = result.NextSelectionUp,
					NextSelectionDown = result.NextSelectionDown,
					NextSelectionLeft = result.NextSelectionLeft,
					NextSelectionRight = ref3,
				},
				testId = `{result.testId}--thumb-up`,
			}, {
				Icon = React.createElement(View, {
					tag = ratingVariants.thumbUpIcon.tag,
					LayoutOrder = 1,
				}, {
					Icon = React.createElement(Icon, {
						name = icon.ThumbUp,
						variant = if isThumbUp then IconVariant.Filled else IconVariant.Regular,
						size = ratingVariants.iconSize,
						style = ratingVariants.text.contentStyle,
						testId = `{result.testId}--thumb-up-icon`,
					}),
				}),
				Text = React.createElement(Text, {
					Text = result.text,
					textStyle = ratingVariants.text.contentStyle,
					tag = ratingVariants.text.tag,
					LayoutOrder = 2,
					testId = `{result.testId}--text`,
				}),
			}),
			Divider = React.createElement(View, {
				tag = ratingVariants.dividerContainer.tag,
				LayoutOrder = 2,
				testId = `{result.testId}--divider`,
			}, {
				Line = React.createElement(Divider, { orientation = Orientation.Vertical }),
			}),
			ThumbDown = React.createElement(View, {
				tag = ratingVariants.thumbDownSegment.tag,
				ref = ref3,
				LayoutOrder = 3,
				onActivated = result.onThumbDown,
				cursor = cursor,
				selection = {
					Selectable = result.Selectable,
					NextSelectionUp = result.NextSelectionUp,
					NextSelectionDown = result.NextSelectionDown,
					NextSelectionLeft = ref2,
					NextSelectionRight = result.NextSelectionRight,
				},
				testId = `{result.testId}--thumb-down`,
			}, {
				Icon = React.createElement(View, {
					tag = ratingVariants.thumbDownIcon.tag,
					LayoutOrder = 1,
				}, {
					Icon = React.createElement(Icon, {
						name = icon.ThumbDown,
						variant = if isThumbDown then IconVariant.Filled else IconVariant.Regular,
						size = ratingVariants.iconSize,
						style = ratingVariants.text.contentStyle,
						testId = `{result.testId}--thumb-down-icon`,
					}),
				}),
			}),
		}
	)
end

return React.memo(React.forwardRef(Rating))