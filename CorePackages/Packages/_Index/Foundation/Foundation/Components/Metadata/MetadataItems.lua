local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)

local MetadataSize = require(Foundation.Enums.MetadataSize)
local Text = require(Foundation.Components.Text)
local Types = require(Foundation.Components.Types)
local useTextSizeOffset = require(Foundation.Providers.Style.useTextSizeOffset)

local MetadataItem = require(script.Parent.MetadataItem)
local useMetadataVariants = require(script.Parent.useMetadataVariants)
local useTruncationFallback = require(script.Parent.useTruncationFallback)

local function MetadataItems(props)
	local len = #props.items
	local result = React.useMemo(function()
		local result = { [props.truncateIndex] = 0 }
		local count = 1
		for i = 1, len do
			if i ~= props.truncateIndex then
				result[i] = count
				count += 1
			end
		end
		return result
	end, { len, props.truncateIndex })
	local textSizeOffset = useTextSizeOffset()
	local text = React.useMemo(
		function(): string
			local texts = {}
			for _, item in props.items do
				local leading = item.leading
				local v = leading == nil and "" or type(leading) == "string" and "icon" or leading.type
				table.insert(texts, `{v}:{item.text}`)
			end
			return table.concat({
				tostring(props.truncateIndex),
				props.size,
				tostring(props.hasSeparator),
				tostring(props.trailing ~= nil),
				tostring(textSizeOffset),
				table.concat(texts, "\0"),
			}, "|")
		end,
		{ props.items, props.truncateIndex, props.size, props.hasSeparator, props.trailing, textSizeOffset }
	)
	local truncationFallback = useTruncationFallback(text, len, props.variantProps.text.fontStyle)
	local result2 = React.useMemo(function()
		local result = {}
		for i = 0, len - 1 do
			result[i] = function(p)
				truncationFallback.onSizeChanged(i, p)
			end
		end
		return result
	end, { len, truncationFallback.onSizeChanged })
	local children = {}

	for index, item in props.items do
		local entry = result[index]
		local shrinkRatio = truncationFallback.getShrinkRatio(entry)
		if index > 1 and props.hasSeparator then
			children[`Separator{index - 1}`] = React.createElement(Text, {
				Text = "·",
				fontStyle = props.variantProps.text.fontStyleOverride,
				tag = props.variantProps.text.tag,
				LayoutOrder = index * 2 - 1,
				testId = `{props.testId}--separator-{index - 1}`,
			})
		end

		local flag = len > 1 and shrinkRatio ~= nil
		children[`Item{index}`] = React.createElement(MetadataItem, {
			index = index,
			text = item.text,
			leading = item.leading,
			trailing = if index == len then props.trailing else nil,
			variantProps = props.variantProps,
			isWrapped = props.maxLines > 1,
			textHeight = props.textHeight,
			shrinkRatio = shrinkRatio,
			minTextWidth = if flag and truncationFallback.isPinned(entry) then truncationFallback.minWidth else nil,
			onTextSizeChanged = if flag and truncationFallback.isDeciding(entry) then result2[entry] else nil,

			LayoutOrder = index * 2,
			testId = props.testId,
		})
	end

	return React.createElement(React.Fragment, nil, children)
end

return MetadataItems