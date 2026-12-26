local SduiFoundation = script:FindFirstAncestor("SduiFoundation")
local parent = SduiFoundation.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)

local ChipSize = Foundation.Enums.ChipSize
local Rating = Foundation.Rating
local RatingValue = Foundation.Enums.RatingValue

local function noop() end

local function SduiRating(props)
	return React.createElement(Rating, {
		text = props.text or "",

		size = if props.size then ChipSize[props.size] else nil,
		value = props.value or RatingValue.None,
		onThumbUp = props.onThumbUp or noop,
		onThumbDown = props.onThumbDown or noop,
		Selectable = props.selectable,
		testId = props.testId,
		AnchorPoint = props.anchorPoint,
		LayoutOrder = props.layoutOrder,
		Position = props.position,
		Visible = props.visible,
		ZIndex = props.zIndex,
	})
end

return React.memo(SduiRating)