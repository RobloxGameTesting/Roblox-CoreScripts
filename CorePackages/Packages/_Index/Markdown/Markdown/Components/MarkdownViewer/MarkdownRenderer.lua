local MessageBusService = game:GetService("MessageBusService")

local parent = script:FindFirstAncestor("Components").Parent
local parent2 = parent.Parent

local React = require(parent2.React)
local Dash = require(parent2.Dash)
local Foundation = require(parent2.Foundation)
local InlineLayout = require(parent2.InlineLayout)
local MarkdownCore = require(parent2.MarkdownCore)

local View = Foundation.View
local Text = Foundation.Text
local Divider = Foundation.Divider

local utils = parent.Utils

local TextElement = InlineLayout.Components.InlineLayoutElements.TextElement
local SelectableTextElement = InlineLayout.Components.InlineLayoutElements.SelectableTextElement
local LinkElement = InlineLayout.Components.InlineLayoutElements.LinkElement
local ImageElement = InlineLayout.Components.InlineLayoutElements.ImageElement
local HardBreakElement = InlineLayout.Components.InlineLayoutElements.HardBreakElement
local mergeContexts = require(utils.mergeContexts)
local processSoftBreaks = require(utils.processSoftBreaks)
local shouldUseTopPadding = require(utils.shouldUseTopPadding)
local TextStyle = require(utils.TextStyle)
local MarkdownTable = require(script.Parent.Parent.NodeRenderers.MarkdownTable)
local renderInline = require(script.Parent.Parent.NodeRenderers.renderInline)
local renderTag = require(script.Parent.Parent.NodeRenderers.renderTag)
local recycledElements = require(script.Parent.Parent.NodeRenderers.recycledElements)
local BulletList = MarkdownCore.Components.BulletList

local getBaseTextElementEngineTags = TextStyle.getBaseTextElementEngineTags
local getCodeTextStyles = TextStyle.getCodeTextStyles
local normalizeStyleFont = TextStyle.normalizeStyleFont

local Types = require(parent.Types)

local Highlighter = MarkdownCore.Utils.Highlighter
local getNodeTypeConfig = require(parent.Utils.getNodeTypeConfig)
local isInlineElement = InlineLayout.Utils.isInlineElement
local Flags = MarkdownCore.Flags
local fFlagMarkdownTables = Flags.FFlagMarkdownTables or Flags.FFlagMarkdownTagFallbacks

local BuilderSans = Enum.Font.BuilderSans
local udim = UDim2.fromOffset(16, 16)

local Code = Enum.Font.Code

local font = Font.new("rbxasset://fonts/families/BuilderMono.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal)

local function fn(p: string)
	print(`[Default link callback]: URL [{p}] is clicked`)
end

local MarkdownRenderer = { renderers = {} }

local function getFontFace(textStyles, p) -- 3 equivalent calls inferred from this helper
	local fontFace = textStyles.fontFace or textStyles.font
	if typeof(fontFace) == "Font" then
		return fontFace
	elseif fontFace then
		return Font.fromEnum(fontFace)
	end
	return Font.fromEnum(p)
end

local function render(data, p)
	if not data then
		return nil
	end

	local renderers
	if fFlagMarkdownTables and p.renderers then
		renderers = p.renderers
	else
		renderers = MarkdownRenderer.renderers
	end
	local renderer = renderers[data.name]
	if not renderer then
		warn(`No renderer found for node: {data.name}`)
		return nil
	end

	local result = renderer(data, p)
	local nodeTypeConfig = getNodeTypeConfig(data)

	local element = if p.recycledInlineLayout then p.recycledInlineLayout.isElement else isInlineElement
	if nodeTypeConfig and not nodeTypeConfig.validateRenderResult(result, element) then
		warn(`Invalid render result for node: {data.name} {data.text} of type: {data.type}`)
	end

	return result
end

local function processChildren(data, p)
	local children = data.children
	if not children then
		return {}
	end

	local nodeTypeConfig = getNodeTypeConfig(data)
	local nodeTypeConfigChildren = nodeTypeConfig and nodeTypeConfig.children or {}

	local result = {}
	for _, child in children do
		local kind = child.type
		if not nodeTypeConfigChildren[kind] then
			warn(
				`Invalid child node type. Parent node: {data.name} {data.text} of type: {data.type} has invalid child node: {child.name} {child.text} of type: {kind}`
			)
		end

		local result2 = render(child, p)
		if result2 then
			if #result2 > 0 then
				for _, v in result2 do
					table.insert(result, v)
				end
			else
				table.insert(result, result2)
			end
		end
	end
	return result
end

local function renderRoot(p, p2)
	return React.createElement(
		View,
		{
			tag = "size-full-0 auto-y col",
			BorderSizePixel = 0,
			backgroundStyle = { Transparency = 1 },
		},
		(p2.processChildren(p, p2))
	)
end

local function renderHeading(p, p2)
	local depth = math.clamp(
		if p.attributes and type(p.attributes.depth) == "number" then p.attributes.depth else 1,
		1,
		#p2.headerStyles
	)

	return React.createElement(View, {
		key = tostring(p.index),
		LayoutOrder = p.index,
		tag = "size-full-0 auto-y",
	}, {
		UIPadding = shouldUseTopPadding(p) and React.createElement("UIPadding", {
			PaddingTop = UDim.new(0, 20),
		}),
		InlineLayout = renderInline(p, mergeContexts(p2, { textStyles = p2.headerStyles[depth] })),
	})
end

local function renderParagraph(p, p2)
	return React.createElement(View, {
		key = tostring(p.index),
		LayoutOrder = p.index,
		tag = "size-full-0 auto-y",
	}, {
		UIPadding = shouldUseTopPadding(p) and React.createElement("UIPadding", {
			PaddingTop = UDim.new(0, 10),
		}),
		InlineLayout = renderInline(p, p2),
	})
end

local function computeLineNumbers(text: string): string
	local len = #text
	local texts = {}
	local i = 1
	local v = 0
	while v <= len do
		local start = string.find(text, "\n", v, true)
		if not start then
			break
		end
		texts[i] = tostring(i)
		i += 1
		v = start + 1
	end

	texts[i] = tostring(i)
	return table.concat(texts, "\n")
end

local function copyToClipboard(text) -- 1 equivalent call inferred from this helper
	pcall(function()
		local messageId = MessageBusService:GetMessageId("ExternalContentSharing", "setClipboardText")

		return MessageBusService:Publish(messageId, { text = text })
	end)
end
local memoize = Dash.memoize(function(text)
	return function()
		copyToClipboard(text) -- inferred equivalent call
	end
end)

local function renderCodeBlock(props, data)
	local language = if props.attributes then props.attributes.language else nil
	local text = props.text
	local text2 = text

	if language == "lua" then
		text2 = Highlighter.highlight(text, data.colorScheme)
	end

	local codeTextStyles = getCodeTextStyles(data)

	local v = {
		TextWrapped = false,
		fontStyle = {
			FontSize = codeTextStyles.textSize,
			Font = if Flags.FFlagMarkdownAssistantParity
				then codeTextStyles.fontFace or font
				else getFontFace(codeTextStyles, Code), -- inferred equivalent call

			LineHeight = codeTextStyles.lineHeight,
		},
		TextXAlignment = Enum.TextXAlignment.Left,
		tag = "auto-xy padding-small align-y-top",
	}

	local v2 = {
		Text = text2,
		textStyle = {
			Color3 = Highlighter.getTokenColor("iden"),
		},
		RichText = true,
		ZIndex = 1,
	}
	local v3 = {
		Text = text,
		textStyle = {
			Color3 = Highlighter.getTokenColor("iden"),
			Transparency = 0.4,
		},
		ZIndex = 0,
		TextSelectable = true,
	}

	local codeBackgroundStyles = data.codeBackgroundStyles or {}
	local backgroundColor3 = codeBackgroundStyles.backgroundColor3 or Highlighter.getTokenColor("background")
	local backgroundTransparency = codeBackgroundStyles.backgroundTransparency or 0

	local text3
	local showLineNumbers = data.codeSettings and data.codeSettings.showLineNumbers
	if showLineNumbers then
		text3 = computeLineNumbers(text)
	end

	local showCopyButton = data.codeSettings and data.codeSettings.showCopyButton

	return React.createElement(
		View,
		{
			key = tostring(props.index),
			LayoutOrder = props.index,
			tag = "size-full-0 auto-y col",
			backgroundStyle = { Transparency = 1 },
			BorderSizePixel = 0,
		},
		{
			UIPadding = React.createElement("UIPadding", {
				PaddingTop = if shouldUseTopPadding(props) then UDim.new(0, 10) else nil,
				PaddingBottom = UDim.new(0, 10),
			}),
			TitleBar = if showCopyButton
				then React.createElement(
					Foundation.View,
					{ tag = "size-full-0 auto-y row align-x-right bg-shift-300 radius-small", LayoutOrder = 1 },
					{
						CopyToClipboardButton = React.createElement(Foundation.IconButton, {
							size = Foundation.Enums.InputSize.Small,
							icon = { name = Foundation.Enums.IconName.TwoStackedSquares },
							onActivated = memoize(text),
						}),
					}
				)
				else nil,

			CodeWrapper = React.createElement(Foundation.View, {
				LayoutOrder = 2,
				tag = {
					["size-full-0 auto-y"] = true,
					["row align-y-center"] = showLineNumbers,
				},
			}, {
				LineNumbers = if showLineNumbers
					then React.createElement(Foundation.Text, {
						Text = text3,
						fontStyle = v.fontStyle,
						LayoutOrder = 1,
						tag = "size-0-0 auto-xy text-align-x-right text-align-y-center padding-small bg-shift-100 content-emphasis",
					})
					else nil,

				ScrollFrameWrapper = React.createElement(Foundation.View, {
					tag = "size-full-0 auto-y fill",
					Size = UDim2.fromScale(1, 0),
					LayoutOrder = 2,
				}, {
					ScrollFrame = React.createElement("ScrollingFrame", {
						BackgroundColor3 = backgroundColor3,
						BackgroundTransparency = backgroundTransparency,
						BorderSizePixel = 0,
						ScrollingDirection = Enum.ScrollingDirection.X,
						Size = UDim2.fromScale(1, 0),
						AutomaticSize = Enum.AutomaticSize.Y,
						AutomaticCanvasSize = Enum.AutomaticSize.X,
					}, {
						HighlightedCode = React.createElement(Text, Dash.join(v, v2)),
						SelectableCodeWrapper = React.createElement(Foundation.View, { tag = v.tag }, {
							SelectableCode = React.createElement("TextBox", {
								Text = v3.Text,
								FontFace = v.fontStyle.Font,
								TextSize = v.fontStyle.FontSize,
								TextColor3 = v3.textStyle.Color3,
								TextTransparency = v3.textStyle.Transparency,
								BackgroundTransparency = 1,
								TextXAlignment = Enum.TextXAlignment.Left,
								TextYAlignment = Enum.TextYAlignment.Center,
								TextEditable = false,
								ZIndex = v3.ZIndex,
								Size = UDim2.fromScale(0, 0),
								AutomaticSize = Enum.AutomaticSize.XY,
								TextWrapped = false,
								ClearTextOnFocus = false,
								LineHeight = data.codeStyles.lineHeight,
							}),
						}),
					}),
				}),
			}),
		}
	)
end

local function renderList(p, p2)
	local items = {}

	local foundChild

	for i = #p.children, 1, -1 do
		local child = p.children[i]
		if child.name == "LIST" then
			foundChild = child
		elseif foundChild then
			table.insert(items, 1, {
				Prefix = if child.attributes then child.attributes.prefix else nil,
				Item = React.createElement(
					View,
					{
						tag = "size-full-0 auto-y col",
						BorderSizePixel = 0,
						backgroundStyle = { Transparency = 1 },
					},
					{
						Item = render(Dash.join(child, { index = 1 }), p2),
						List = render(Dash.join(foundChild, { index = 2 }), p2),
					}
				),
			})

			foundChild = nil
		else
			table.insert(items, 1, {
				Prefix = if child.attributes then child.attributes.prefix else nil,
				Item = render(child, p2),
			})
		end
	end

	return React.createElement(BulletList, {
		key = tostring(p.index),
		LayoutOrder = p.index,

		Items = items,
		TextWrapped = true,
		ListStyle = {
			Font = if Flags.FFlagMarkdownAssistantParity
				then p2.textStyles.fontFace
				else getFontFace(p2.textStyles, BuilderSans), -- inferred equivalent call
			TextColor = if typeof(p2.textStyles.color) == "string"
				then Color3.fromHex(p2.textStyles.color)
				else p2.textStyles.color,
			TextSize = p2.textStyles.textSize,
			LineHeight = p2.textStyles.textSize,
		},
		tag = "size-full-0 auto-y",
	}, {
		UIPadding = shouldUseTopPadding(p) and React.createElement("UIPadding", {
			PaddingTop = UDim.new(0, 10),
		}),
	})
end

local function renderListItem(p, p2)
	return React.createElement(View, {
		key = tostring(p.index),
		LayoutOrder = p.index,
		tag = "size-full-0 auto-y",
	}, { InlineLayout = renderInline(p, p2) })
end

local function renderStyledText(p, p2)
	local style = if p.attributes and p.attributes.style then p.attributes.style else nil
	local textStyles = {}
	if style == "BOLD" or style == "BOLD_2" then
		textStyles.bold = true
	elseif style == "ITALIC" or style == "ITALIC_2" then
		textStyles.italic = true
	elseif style == "UNDERLINE" then
		textStyles.underline = true
	elseif style == "STRIKE" then
		textStyles.strike = true
	elseif style == "INLINE_CODE" then
		local codeStyles = p2.codeStyles
		textStyles = Dash.joinDeep(codeStyles, { selectable = true })
	end
	return (p2.processChildren(p, mergeContexts(p2, { textStyles = textStyles })))
end

local function renderText(p, p2)
	local fontFace
	if Flags.FFlagMarkdownAssistantParity then
		fontFace = p2.textStyles.fontFace
	else
		fontFace = getFontFace(p2.textStyles, BuilderSans) -- inferred equivalent call
	end
	local color
	if typeof(p2.textStyles.color) == "string" then
		color = Color3.fromHex(p2.textStyles.color)
	else
		color = p2.textStyles.color
	end

	if p2.recycledInlineLayout then
		return recycledElements.text(p2.recycledInlineLayout, p, p2.textStyles, fontFace, color)
	end
	local v = {
		LayoutOrder = p.index,
		Text = processSoftBreaks(p.text),
		EngineTags = getBaseTextElementEngineTags(p2.textStyles),
		fontStyle = {
			Font = fontFace,
			FontSize = p2.textStyles.textSize,
		},
		textStyle = {
			Color3 = color,
			Transparency = p2.textStyles.transparency,
		},
		viewTags = p2.textStyles.viewTags,
		tag = if Flags.FFlagMarkdownTables then p2.textStyles.textTags else nil,
	}
	if p2.textStyles.selectable then
		return SelectableTextElement.new(v)
	end
	return TextElement.new(v)
end

local function renderHardBreak(_, p)
	if p.recycledInlineLayout then
		return p.recycledInlineLayout.HardBreak
	end
	return HardBreakElement
end

local function renderLink(p, data)
	local url = p.attributes and p.attributes.url or p.url or ""
	local result = data.processChildren(
		p,
		mergeContexts(data, {
			textStyles = { color = data.linkStyles.linkColor },
		})
	)
	local function onActivated()
		data.linkCallback(url)
	end

	if data.recycledInlineLayout then
		return recycledElements.link(data.recycledInlineLayout, result, onActivated)
	end
	local filtered = Dash.filter(result, function(p)
		return isInlineElement(p) and p ~= HardBreakElement
	end)
	return LinkElement.new(filtered, { onActivated = onActivated })
end

local function renderThematicBreak(p)
	return React.createElement(View, {
		key = tostring(p.index),
		tag = "size-full-0 auto-y",
		LayoutOrder = p.index,
	}, {
		UIPadding = shouldUseTopPadding(p) and React.createElement("UIPadding", {
			PaddingTop = UDim.new(0, 10),
		}),

		Divider = React.createElement(Divider),
	})
end

local function renderBlockquote(p, p2)
	return React.createElement(View, {
		key = tostring(p.index),
		LayoutOrder = p.index,
		tag = "size-full-0 auto-y padding-small",
		backgroundStyle = { Transparency = 1 },
	}, {
		InlineLayoutWrapper = React.createElement(View, {
			backgroundStyle = {
				Transparency = 0.9,
				Color3 = Color3.fromRGB(163, 162, 165),
			},
			tag = "size-full-0 auto-y",
		}, {
			InlineLayout = renderInline(
				p,
				mergeContexts(p2, { textStyles = { italic = true, transparency = 0.5 } })
			),
		}),
	})
end

local function renderImage(node, p)
	local url = node.attributes and node.attributes.url or node.url or nil

	if p.recycledInlineLayout then
		local size = p.imageStyles.size or udim
		return recycledElements.image(
			p.recycledInlineLayout,
			url,
			size.X.Offset,
			size.Y.Offset,
			p.imageStyles
		)
	end
	return ImageElement.new({
		LayoutOrder = node.index,
		Image = url,
		Size = p.imageStyles.size,
		backgroundStyle = {
			Transparency = p.imageStyles.backgroundTransparency,
			Color3 = p.imageStyles.backgroundColor3,
		},
		imageStyle = { Transparency = p.imageStyles.transparency },
		ScaleType = p.imageStyles.scaleType,
		ResampleMode = p.imageStyles.resampleMode,
		tag = p.imageStyles.tags,
	})
end

MarkdownRenderer.defaultRenderers = {
	ROOT = renderRoot,
	HEADING = renderHeading,
	PARAGRAPH = renderParagraph,
	CODE_BLOCK = renderCodeBlock,
	STYLED_TEXT = renderStyledText,
	TEXT = renderText,
	LINK = renderLink,
	LIST = renderList,
	LIST_ITEM = renderListItem,
	DIVIDER = renderThematicBreak,
	QUOTE = renderBlockquote,
	IMAGE = renderImage,
	["TAG"] = renderTag,
	BREAK = renderHardBreak,
	LINE_BREAK = renderHardBreak,
}

if Flags.FFlagMarkdownTables then
	MarkdownRenderer.defaultRenderers.TABLE = MarkdownTable.renderTable
	MarkdownRenderer.defaultRenderers.TABLE_ROW = MarkdownTable.renderTableRow
	MarkdownRenderer.defaultRenderers.TABLE_HEADER = MarkdownTable.renderTableRow
	MarkdownRenderer.defaultRenderers.TABLE_CELL = MarkdownTable.renderTableCell
end
if Flags.FFlagMarkdownTagFallbacks then
	MarkdownRenderer.defaultRenderers.ACTION = renderText
end

function MarkdownRenderer.render(data, data2)
	MarkdownRenderer.renderers = data2.userRenderers

	local clone = table.clone(data2.markdownRendererProps or {})

	local v

	if Flags.FFlagMarkdownAssistantParity then
		clone.textStyles = normalizeStyleFont(clone.textStyles)
		clone.codeStyles = normalizeStyleFont(clone.codeStyles)
		if clone.headerStyles then
			clone.headerStyles = Dash.map(clone.headerStyles, normalizeStyleFont)
		end

		local bodyMedium = data2.tokens.Typography.BodyMedium
		local fontFace = normalizeStyleFont({ font = bodyMedium.Font }).fontFace
		local fontSize = bodyMedium.FontSize

		v = {
			textStyles = {
				textSize = fontSize,
				fontFace = fontFace,
			},
			codeStyles = {
				textSize = fontSize,
				fontFace = font,
				lineHeight = 1.111,
			},
			headerStyles = {
				[1] = { textSize = fontSize * 3, fontFace = fontFace },
				[2] = { textSize = fontSize * 2.5, fontFace = fontFace },
				[3] = { textSize = fontSize * 2, fontFace = fontFace },
				[4] = { textSize = fontSize * 1.5, fontFace = fontFace },
				[5] = { textSize = fontSize * 1.5, fontFace = fontFace },
				[6] = { textSize = fontSize * 1.5, fontFace = fontFace },
			},
		}
	else
		v = {
			textStyles = {
				textSize = 18,
				font = BuilderSans,
			},
			codeStyles = {
				textSize = 18,
				font = Code,
				lineHeight = 1.111,
			},
			headerStyles = {
				[1] = { textSize = 54, font = BuilderSans },
				[2] = { textSize = 45, font = BuilderSans },
				[3] = { textSize = 36, font = BuilderSans },
				[4] = { textSize = 27, font = BuilderSans },
			},
		}
	end

	local joined = Dash.joinDeep({
		textStyles = v.textStyles,
		codeStyles = v.codeStyles,
		headerStyles = v.headerStyles,
		imageStyles = { size = udim },
		linkStyles = {
			linkColor = `#{data2.tokens.Color.Content.Link.Color3:ToHex()}`,
		},
		isInline = false,
		linkCallback = data2.linkCallback or fn,
		colorScheme = data2.colorScheme,
		processChildren = processChildren,
		recycledInlineLayout = data2.recycledInlineLayout,
	}, clone)
	if fFlagMarkdownTables then
		joined.renderers = data2.userRenderers
	end

	table.freeze(joined)

	return render(data, joined)
end

return MarkdownRenderer