local Markdown = script:FindFirstAncestor("Markdown")
local parent = Markdown.Parent
local Types = require(Markdown.Types)
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local Dash = require(parent.Dash)
local Flags = require(parent.MarkdownCore).Flags

local InlineLayout = require(parent.InlineLayout)
local ImageElement = InlineLayout.Components.InlineLayoutElements.ImageElement
local joinTags = require(Markdown.Utils.joinTags)
local mergeContexts = require(Markdown.Utils.mergeContexts)
local NodeType = require(Markdown.Enums.NodeType)

local function bold()
	return { bold = true }
end

local function italic()
	return { italic = true }
end

local function strike()
	return { strike = true }
end

local function code(p)
	return Dash.joinDeep(p.codeStyles, { selectable = true })
end

local byText = {
	b = bold,
	strong = bold,
	i = italic,
	em = italic,
	s = strike,
	del = strike,
	strike = strike,
	code = code,
	kbd = code,
}
local recycledElements = require(script.Parent.recycledElements)

local function renderTag(props, data)
	if props.text == "img" then
		local size = data.imageStyles.size
		local xOffset
		if props.attributes and props.attributes.width then
			xOffset = props.attributes.width
		else
			xOffset = size.Width.Offset
		end
		local yOffset
		if props.attributes and props.attributes.height then
			yOffset = props.attributes.height
		else
			yOffset = size.Height.Offset
		end

		if data.isInline and data.recycledInlineLayout then
			return recycledElements.image(
				data.recycledInlineLayout,
				if props.attributes and props.attributes.src then tostring(props.attributes.src) else "",
				tonumber(xOffset) or size.Width.Offset,
				tonumber(yOffset) or size.Height.Offset,
				data.imageStyles
			)
		end
		if data.isInline then
			return ImageElement.new({
				LayoutOrder = props.index,
				Image = if props.attributes and props.attributes.src then props.attributes.src else "",
				Size = UDim2.fromOffset(xOffset, yOffset),
				backgroundStyle = {
					Transparency = data.imageStyles.backgroundTransparency,
					Color3 = data.imageStyles.backgroundColor3,
				},
				imageStyle = { Transparency = data.imageStyles.transparency },
				ScaleType = data.imageStyles.scaleType,
				ResampleMode = data.imageStyles.resampleMode,
				tag = data.imageStyles.tags,
			})
		end
		return React.createElement("ImageLabel", {
			key = tostring(props.index),
			LayoutOrder = props.index,
			Image = if props.attributes and props.attributes.src then props.attributes.src else "",
			Size = UDim2.fromOffset(xOffset, yOffset),
			BackgroundColor3 = data.imageStyles.backgroundColor3,
			BackgroundTransparency = data.imageStyles.backgroundTransparency,
			ImageTransparency = data.imageStyles.transparency,
			ScaleType = data.imageStyles.scaleType,
			ResampleMode = data.imageStyles.resampleMode,

			[React.Tag] = joinTags("X-PadS X-Middle", data.imageStyles.tags),
		})
	elseif props.text == "Button" then
		if not props.attributes or not props.attributes.text or not props.attributes.url then
			warn("Button tag misses required text and url attributes")
			return nil
		end
		return React.createElement(Foundation.Button, {
			key = tostring(props.index),
			LayoutOrder = props.index,
			text = props.attributes.text,
			icon = props.attributes.icon,
			onActivated = function()
				data.linkCallback(props.attributes.url)
			end,
			tag = "auto-xy",
		})
	elseif props.text == "font" then
		local color = if props.attributes and props.attributes.color then props.attributes.color else nil
		return data.processChildren(props, mergeContexts(data, { textStyles = { color = color } }))
	elseif Flags.FFlagMarkdownTagFallbacks then
		local href = props.attributes and props.attributes.href

		if props.text == "a" and href and data.renderers and data.renderers.LINK then
			return data.renderers.LINK(
				Dash.join(props, {
					attributes = Dash.join(props.attributes, { url = href }),
				}),
				data
			)
		end
		if props.type == NodeType.InlineSpan then
			local fn = byText[props.text]
			local textStyles = if fn then fn(data) else {}

			return data.processChildren(
				props,
				mergeContexts(data, { textStyles = textStyles })
			)
		end

		return React.createElement(Foundation.View, {
			key = tostring(props.index),
			tag = "size-full-0 auto-y col",
			LayoutOrder = props.index,
		}, (data.processChildren(props, data)))
	end
	return nil
end

return renderTag