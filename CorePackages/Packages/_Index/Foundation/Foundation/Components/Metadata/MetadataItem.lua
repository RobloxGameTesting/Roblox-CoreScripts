local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)

local AccessoryType = require(Foundation.Enums.AccessoryType)
local Text = require(Foundation.Components.Text)
local Types = require(Foundation.Components.Types)
local View = require(Foundation.Components.View)

local MetadataAccessory = require(script.Parent.MetadataAccessory)
local useMetadataVariants = require(script.Parent.useMetadataVariants)

local function MetadataItem(props)
	local callback = React.useCallback(function(value)
		if value == nil then
			return 0
		end
		local width
		if type(value) ~= "string" and value.type == AccessoryType.Avatar then
			width = props.variantProps.accessory.avatarWidth
		else
			width = props.variantProps.accessory.width
		end
		return width + props.variantProps.item.gap
	end, { props.variantProps.accessory, props.variantProps.item.gap })

	local x
	if props.minTextWidth then
		x = props.minTextWidth + callback(props.leading) + callback(props.trailing)
	end

	return React.createElement(View, {
		tag = props.variantProps.item.tag,
		flexItem = if props.shrinkRatio
			then { FlexMode = Enum.UIFlexMode.Custom, ShrinkRatio = props.shrinkRatio, GrowRatio = 0 }
			else nil,

		sizeConstraint = if x then { MinSize = Vector2.new(x, 0) } else nil,
		LayoutOrder = props.LayoutOrder,
		testId = `{props.testId}--item-{props.index}`,
	}, {
		Leading = if props.leading
			then React.createElement(MetadataAccessory, {
				config = props.leading,
				variant = props.variantProps.accessory,
				LayoutOrder = 1,
				testId = `{props.testId}--item-{props.index}--leading`,
			})
			else nil,

		Text = React.createElement(Text, {
			Text = props.text,
			fontStyle = props.variantProps.text.fontStyleOverride,
			OpenTypeFeatures = props.variantProps.text.openTypeFeatures,
			tag = if props.isWrapped
				then props.variantProps.wrappedText.tag
				elseif props.shrinkRatio then props.variantProps.truncatedText.tag
				else props.variantProps.text.tag,
			sizeConstraint = if props.isWrapped then { MaxSize = Vector2.new(math.huge, props.textHeight) } else nil,
			onAbsoluteSizeChanged = props.onTextSizeChanged,
			LayoutOrder = 3,
			testId = `{props.testId}--text-{props.index}`,
		}),
		Trailing = if props.trailing
			then React.createElement(MetadataAccessory, {
				config = props.trailing,
				variant = props.variantProps.accessory,
				LayoutOrder = 4,
				testId = `{props.testId}--trailing`,
			})
			else nil,
	})
end

return React.memo(MetadataItem)