local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)

local Flags = require(Foundation.Utility.Flags)
local MetadataSize = require(Foundation.Enums.MetadataSize)
local Text = require(Foundation.Components.Text)
local Types = require(Foundation.Components.Types)
local View = require(Foundation.Components.View)
local getMultiLineTextHeight = require(Foundation.Utility.getMultiLineTextHeight)
local useTextSizeOffset = require(Foundation.Providers.Style.useTextSizeOffset)
local useTokens = require(Foundation.Providers.Style.useTokens)
local withCommonProps = require(Foundation.Utility.withCommonProps)
local withDefaults = require(Foundation.Utility.withDefaults)

local MetadataAccessory = require(script.Parent.MetadataAccessory)
local MetadataItems = require(script.Parent.MetadataItems)
local useMetadataVariants = require(script.Parent.useMetadataVariants)

local v = {
	size = MetadataSize.Medium,
	maxLines = 1,
	hasSeparator = true,
	testId = "--foundation-metadata",
}

local function Metadata(p, ref)
	local result = withDefaults(p, v)
	local tokens = useTokens()
	local textSizeOffset = useTextSizeOffset()
	local variantProps = useMetadataVariants(tokens, result.size, not result.hasSeparator)
	local fontStyle = variantProps.text.fontStyle
	local isString = type(result.text) == "string" or result.text.text ~= nil

	local text = if isString then { result.text } else result.text
	local items = {}
	for _, text2 in text do
		table.insert(items, if type(text2) == "string" then { text = text2 } else text2)
	end
	local len = #items
	local truncateIndex = math.clamp(result.truncateIndex or len, 1, math.max(len, 1))
	local maxLines = if isString then math.max(result.maxLines, 1) else 1

	local multiLineTextHeight = getMultiLineTextHeight(
		(fontStyle.FontSize or 0) + textSizeOffset,
		maxLines,
		fontStyle.LineHeight or 1
	)
	local children = {}

	if Flags.FoundationMetadataTruncateFallback then
		children.Items = React.createElement(MetadataItems, {
			items = items,
			trailing = result.trailing,
			truncateIndex = truncateIndex,
			maxLines = maxLines,
			textHeight = multiLineTextHeight,
			hasSeparator = result.hasSeparator,
			size = result.size,
			variantProps = variantProps,
			testId = result.testId,
		})
	else
		for i, item in items do
			if i > 1 and result.hasSeparator then
				children[`Separator{i - 1}`] = React.createElement(Text, {
					Text = "·",
					fontStyle = variantProps.text.fontStyleOverride,
					tag = variantProps.text.tag,
					LayoutOrder = i * 2 - 1,
					testId = `{result.testId}--separator-{i - 1}`,
				})
			end

			local leading
			if item.leading then
				leading = React.createElement(MetadataAccessory, {
					config = item.leading,
					variant = variantProps.accessory,
					LayoutOrder = 1,
					testId = `{result.testId}--item-{i}--leading`,
				})
			end

			local trailing
			if i == len and result.trailing then
				trailing = React.createElement(MetadataAccessory, {
					config = result.trailing,
					variant = variantProps.accessory,
					LayoutOrder = 4,
					testId = `{result.testId}--trailing`,
				})
			end

			children[`Item{i}`] = React.createElement(View, {
				tag = if i == truncateIndex then variantProps.truncatedItem.tag else variantProps.item.tag,
				LayoutOrder = i * 2,
				testId = `{result.testId}--item-{i}`,
			}, {
				Leading = leading,
				Text = React.createElement(Text, {
					Text = item.text,
					fontStyle = variantProps.text.fontStyleOverride,
					OpenTypeFeatures = variantProps.text.openTypeFeatures,
					tag = if maxLines > 1
						then variantProps.wrappedText.tag
						elseif i == truncateIndex then variantProps.truncatedText.tag
						else variantProps.text.tag,
					sizeConstraint =
						if maxLines > 1 then { MaxSize = Vector2.new(math.huge, multiLineTextHeight) } else nil,
					LayoutOrder = 3,
					testId = `{result.testId}--text-{i}`,
				}),
				Trailing = trailing,
			})
		end
	end

	return React.createElement(
		View,
		withCommonProps(result, {
			tag = variantProps.container.tag,
			ref = ref,
		}),
		children
	)
end

return React.memo(React.forwardRef(Metadata))