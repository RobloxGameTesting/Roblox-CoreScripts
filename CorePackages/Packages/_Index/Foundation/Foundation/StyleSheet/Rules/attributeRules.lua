local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent
local Dash = require(parent.Dash)
local Tokens = require(Foundation.Providers.Style.Tokens)
local Types = require(script.Parent.Types)
local cornerRules = require(script.Parent.cornerRules)
local shadowRules = require(script.Parent.shadowRules)
local tokenAttributePascalName = require(script.Parent.Parent.tokenAttributePascalName)

local function kebabToPascal(text: string)
	local text2 = text:gsub("^%-?(.)", function(text)
		return text:upper()
	end)

	text2 = text2:gsub("%-(.)", function(text)
		return text:upper()
	end)

	return text2
end

local function getTextPadding(p, nominalScale: number): UDim -- 2 equivalent calls inferred from this helper
	local ratio = p.TextSize / nominalScale
	local product = p.LineHeight * nominalScale
	local difference = ratio * product - p.TextSize
	return UDim.new(0, difference / 2)
end

local function DefaultSizeRules(bodylarge, nominalScale: number)
	local textPadding = getTextPadding(bodylarge, nominalScale) -- inferred equivalent call
	return {
		{
			tag = "text-size-defaults",
			priority = -1,
			properties = {
				TextSize = "$TextSizeBodyLarge",
				LineHeight = bodylarge.LineHeight,
			},
			children = {
				{
					tag = "text-size-defaults",
					pseudo = "UIPadding",
					priority = -1,
					properties = {
						PaddingTop = "$TextPaddingBodyLarge",
						PaddingBottom = "$TextPaddingBodyLarge",
					},
					attributes = {
						{
							name = "TextPaddingBodyLarge",
							value = textPadding,
						},
					},
				},
			},
			attributes = {
				{
					name = "TextSizeBodyLarge",
					value = bodylarge.TextSize,
				},
			},
		},
	}
end

local function ListLayoutSpacingRules(gaps, gutters)
	local list = {}

	for _, gap in gaps do
		local text = kebabToPascal(gap.name)
		table.insert(list, {
			tag = `gap-{gap.name}`,
			pseudo = "UIListLayout",
			properties = { Padding = `$Gap{text}` },
			attributes = {
				{
					name = `Gap{text}`,
					value = gap.size,
				},
			},
		})
	end

	local list2 = {}

	for _, gutter in gutters do
		local text = kebabToPascal(gutter.name)
		table.insert(list2, {
			tag = `gutter-{gutter.name}`,
			pseudo = "UIListLayout",
			properties = { Padding = `$Gutter{text}` },
			attributes = {
				{
					name = `Gutter{text}`,
					value = gutter.size,
				},
			},
		})
	end

	return Dash.joinArrays(list, list2)
end

local function CornerRules(radii) -- 1 equivalent call inferred from this helper
	return cornerRules(radii, function(p)
		local text = kebabToPascal(p.name)
		return {
			cornerValue = `$Radius{text}`,
			attributes = {
				{
					name = `Radius{text}`,
					value = p.size,
				},
			},
		}
	end)
end

local function ShadowRules(gui) -- 1 equivalent call inferred from this helper
	return shadowRules(gui)
end

local function SizeRules(sizes)
	local result = {}

	for _, size in sizes do
		local text = kebabToPascal(size.name)
		table.insert(result, {
			tag = `size-{size.name}`,
			properties = { Size = `$Size{text}` },
			attributes = {
				{
					name = `Size{text}`,
					value = UDim2.new(size.size, size.size),
				},
			},
		})

		for _, size2 in sizes do
			local text2 = kebabToPascal(size2.name)
			table.insert(result, {
				tag = `size-{size.name}-{size2.name}`,
				properties = { Size = `$Size{text}_{text2}` },
				attributes = {
					{
						name = `Size{text}_{text2}`,
						value = UDim2.new(size.size, size2.size),
					},
				},
			})
		end
	end

	return result
end

local function TypographyRules(typography, nominalScale: number)
	local result = {}

	for k, item in typography do
		local text = kebabToPascal(k)
		local textPadding = getTextPadding(item, nominalScale) -- inferred equivalent call
		table.insert(result, {
			tag = `text-{k}`,
			properties = {
				FontFace = `$Font{text}`,
				TextSize = `$TextSize{text}`,
				LineHeight = item.LineHeight,
			},
			attributes = {
				{
					name = `Font{text}`,
					value = item.Font,
				},
				{
					name = `TextSize{text}`,
					value = item.TextSize,
				},
			},
			children = {
				{
					tag = `text-{k}`,
					pseudo = "UIPadding",
					priority = 0,
					properties = {
						PaddingTop = `$TextPadding{text}`,
						PaddingBottom = `$TextPadding{text}`,
					},
					attributes = {
						{
							name = `TextPadding{text}`,
							value = textPadding,
						},
					},
				},
			},
		})
	end

	return result
end

local function PaddingRules(paddings, margins)
	local result = {}

	local v = {
		x = { "PaddingLeft", "PaddingRight" },
		y = { "PaddingTop", "PaddingBottom" },
		top = { "PaddingTop" },
		bottom = { "PaddingBottom" },
		left = { "PaddingLeft" },
		right = { "PaddingRight" },
	}

	for _, padding in paddings do
		local text = kebabToPascal(padding.name)
		table.insert(result, {
			tag = `padding-{padding.name}`,
			pseudo = "UIPadding",
			properties = {
				PaddingTop = `$Padding{text}`,
				PaddingBottom = `$Padding{text}`,
				PaddingLeft = `$Padding{text}`,
				PaddingRight = `$Padding{text}`,
			},
			attributes = {
				{
					name = `Padding{text}`,
					value = padding.size,
				},
			},
		})
	end

	for _, margin in margins do
		local text = kebabToPascal(margin.name)
		table.insert(result, {
			tag = `margin-{margin.name}`,
			pseudo = "UIPadding",
			properties = {
				PaddingTop = `$Margin{text}`,
				PaddingBottom = `$Margin{text}`,
				PaddingLeft = `$Margin{text}`,
				PaddingRight = `$Margin{text}`,
			},
			attributes = {
				{
					name = `Margin{text}`,
					value = margin.size,
				},
			},
		})
	end

	for k, keys in v do
		for _, padding in paddings do
			local text = kebabToPascal(padding.name)
			local properties = {}
			for _, key in keys do
				properties[key] = `$Padding{text}`
			end
			table.insert(result, {
				tag = `padding-{k}-{padding.name}`,
				pseudo = "UIPadding",
				properties = properties,
				attributes = {
					{
						name = `Padding{text}`,
						value = padding.size,
					},
				},
			})
		end

		for _, margin in margins do
			local text = kebabToPascal(margin.name)
			local properties = {}
			for _, key in keys do
				properties[key] = `$Margin{text}`
			end
			table.insert(result, {
				tag = `margin-{k}-{margin.name}`,
				pseudo = "UIPadding",
				properties = properties,
				attributes = {
					{
						name = `Margin{text}`,
						value = margin.size,
					},
				},
			})
		end
	end

	return result
end

local dict = {
	Content = { "content" },
	Stroke = { "stroke" },
	Shift = { "bg" },
	Surface = { "bg" },
	OverMedia = { "bg" },
	System = { "bg", "content", "stroke" },
	Extended = {},
	Common = {},
	Selection = {},
	State = {},
	None = {},
}

local function GuiObjectDefaultRules()
	return {
		{
			tag = "gui-object-defaults",
			priority = -1,
			properties = { BackgroundTransparency = 1 },
		},
	}
end

local function DefaultFontRules(gui)
	local font = gui.Typography.BodyLarge.Font
	return {
		{
			tag = "text-defaults",
			priority = -1,
			properties = { FontFace = "$FontBodyLarge" },
			attributes = {
				{
					name = "FontBodyLarge",
					value = font,
				},
			},
		},
	}
end

local function DefaultColorRules(gui)
	local color3 = gui.Color.Content.Default.Color3
	local transparency = gui.Color.Content.Default.Transparency
	return {
		{
			tag = "text-color-defaults",
			priority = -1,
			properties = {
				TextColor3 = "$ColorContentDefaultColor3",
				TextTransparency = "$ColorContentDefaultTransparency",
			},
			attributes = {
				{
					name = "ColorContentDefaultColor3",
					value = color3,
				},
				{
					name = "ColorContentDefaultTransparency",
					value = transparency,
				},
			},
		},
	}
end

local function BackgroundRules(colors, variants)
	local result = {}

	for k, color in colors do
		if table.find(dict[k], "bg") then
			for k2, v in color do
				local result2 = tokenAttributePascalName(k, k2)
				table.insert(result, {
					tag = `bg-{k2}`,
					properties = {
						BackgroundColor3 = `$Color{k}{result2}Color3`,
						BackgroundTransparency = `$Color{k}{result2}Transparency`,
					},
					attributes = {
						{
							name = `Color{k}{result2}Color3`,
							value = v.Color3,
						},
						{
							name = `Color{k}{result2}Transparency`,
							value = v.Transparency,
						},
					},
				})
			end
		end
	end

	for k, variant in variants do
		local text = kebabToPascal(k)
		table.insert(result, {
			tag = `bg-{k}`,
			properties = {
				BackgroundColor3 = `$Color{text}BackgroundColor3`,
				BackgroundTransparency = `$Color{text}BackgroundTransparency`,
			},
			attributes = {
				{
					name = `Color{text}BackgroundColor3`,
					value = variant.Background.Color3,
				},
				{
					name = `Color{text}BackgroundTransparency`,
					value = variant.Background.Transparency,
				},
			},
		})
	end

	return result
end

local function StrokeSizeRules(strokes)
	local result = {}

	for _, stroke in strokes do
		if stroke.name == "none" then
			continue
		end

		local text = kebabToPascal(stroke.name)
		table.insert(result, {
			tag = `stroke-{stroke.name}`,
			pseudo = "UIStroke",
			properties = { Thickness = `$StrokeThickness{text}` },
			attributes = {
				{
					name = `StrokeThickness{text}`,
					value = stroke.size,
				},
			},
		})
	end

	return result
end

local function StrokeRules(colors, variants)
	local result = {}

	for k, color in colors do
		if table.find(dict[k], "stroke") then
			for k2, v in color do
				local result2 = tokenAttributePascalName(k, k2)
				table.insert(result, {
					tag = `stroke-{k2}`,
					pseudo = "UIStroke",
					properties = {
						Color = `$Color{k}{result2}Color3`,
						Transparency = `$Color{k}{result2}Transparency`,
					},
					attributes = {
						{
							name = `Color{k}{result2}Color3`,
							value = v.Color3,
						},
						{
							name = `Color{k}{result2}Transparency`,
							value = v.Transparency,
						},
					},
				})
			end
		end
	end

	for k, variant in variants do
		local text = kebabToPascal(k)
		table.insert(result, {
			tag = `stroke-{k}`,
			pseudo = "UIStroke",
			properties = {
				Color = `$Color{text}BorderColor3`,
				Transparency = `$Color{text}BorderTransparency`,
			},
			attributes = {
				{
					name = `Color{text}BorderColor3`,
					value = variant.Border.Color3,
				},
				{
					name = `Color{text}BorderTransparency`,
					value = variant.Border.Transparency,
				},
			},
		})
	end

	local borderStrokePositions = {
		center = Enum.BorderStrokePosition.Center,
		inner = Enum.BorderStrokePosition.Inner,
		outer = Enum.BorderStrokePosition.Outer,
	}

	for k, borderStrokePosition in borderStrokePositions do
		table.insert(result, {
			tag = `stroke-position-{k}`,
			pseudo = "UIStroke",
			properties = { BorderStrokePosition = borderStrokePosition },
		})
	end

	return result
end

local function ContentRules(colors, variants)
	local result = {}

	for k, color in colors do
		if table.find(dict[k], "content") then
			for k2, v in color do
				local result2 = tokenAttributePascalName(k, k2)
				table.insert(result, {
					tag = `content-{k2}`,
					properties = {
						ImageColor3 = `$Color{k}{result2}Color3`,
						ImageTransparency = `$Color{k}{result2}Transparency`,
						TextColor3 = `$Color{k}{result2}Color3`,
						TextTransparency = `$Color{k}{result2}Transparency`,
					},
					attributes = {
						{
							name = `Color{k}{result2}Color3`,
							value = v.Color3,
						},
						{
							name = `Color{k}{result2}Transparency`,
							value = v.Transparency,
						},
					},
				})
			end
		end
	end

	for k, variant in variants do
		local text = kebabToPascal(k)
		table.insert(result, {
			tag = `content-{k}`,
			properties = {
				ImageColor3 = `$Color{text}ForegroundColor3`,
				ImageTransparency = `$Color{text}ForegroundTransparency`,
				TextColor3 = `$Color{text}ForegroundColor3`,
				TextTransparency = `$Color{text}ForegroundTransparency`,
			},
			attributes = {
				{
					name = `Color{text}ForegroundColor3`,
					value = variant.Foreground.Color3,
				},
				{
					name = `Color{text}ForegroundTransparency`,
					value = variant.Foreground.Transparency,
				},
			},
		})
	end

	return result
end

local function DeprecatedColorRules(colors)
	local result = {}

	local system = colors.System

	for k, v in system do
		local text = k:sub(8)
		local result2 = tokenAttributePascalName("System", k)

		table.insert(result, {
			tag = `bg-{text}`,
			properties = {
				BackgroundColor3 = `$ColorSystem{result2}Color3`,
				BackgroundTransparency = `$ColorSystem{result2}Transparency`,
			},
			attributes = {
				{
					name = `ColorSystem{result2}Color3`,
					value = v.Color3,
				},
				{
					name = `ColorSystem{result2}Transparency`,
					value = v.Transparency,
				},
			},
			deprecatedFor = `bg-{k}`,
		})

		if text ~= "emphasis" then
			table.insert(result, {
				tag = `content-{text}`,
				properties = {
					ImageColor3 = `$ColorSystem{result2}Color3`,
					ImageTransparency = `$ColorSystem{result2}Transparency`,
					TextColor3 = `$ColorSystem{result2}Color3`,
					TextTransparency = `$ColorSystem{result2}Transparency`,
				},
				attributes = {
					{
						name = `ColorSystem{result2}Color3`,
						value = v.Color3,
					},
					{
						name = `ColorSystem{result2}Transparency`,
						value = v.Transparency,
					},
				},
				deprecatedFor = `content-{k}`,
			})

			table.insert(result, {
				tag = `stroke-{text}`,
				pseudo = "UIStroke",
				properties = {
					Color = `$ColorSystem{result2}Color3`,
					Transparency = `$ColorSystem{result2}Transparency`,
				},
				attributes = {
					{
						name = `ColorSystem{result2}Color3`,
						value = v.Color3,
					},
					{
						name = `ColorSystem{result2}Transparency`,
						value = v.Transparency,
					},
				},
				deprecatedFor = `stroke-{k}`,
			})
		end
	end

	return result
end

local function EngineDefaultBypassRules()
	return {
		{
			tag = "x-default-transparency",
			properties = { BackgroundTransparency = 0 },
		},

		{
			tag = "x-default-text-size",
			properties = { TextSize = 8 },
		},
	}
end

local function ListLayoutRules()
	local list = {
		{
			tag = "row",
			pseudo = "UIListLayout",
			properties = {
				FillDirection = Enum.FillDirection.Horizontal,
				SortOrder = Enum.SortOrder.LayoutOrder,
			},
		},
		{
			tag = "col",
			pseudo = "UIListLayout",
			properties = {
				FillDirection = Enum.FillDirection.Vertical,
				SortOrder = Enum.SortOrder.LayoutOrder,
			},
		},
	}

	local list2 = {
		{
			tag = "align-x-left",
			pseudo = "UIListLayout",
			properties = { HorizontalAlignment = Enum.HorizontalAlignment.Left },
		},
		{
			tag = "align-x-center",
			pseudo = "UIListLayout",
			properties = { HorizontalAlignment = Enum.HorizontalAlignment.Center },
		},
		{
			tag = "align-x-right",
			pseudo = "UIListLayout",
			properties = { HorizontalAlignment = Enum.HorizontalAlignment.Right },
		},
		{
			tag = "align-y-top",
			pseudo = "UIListLayout",
			properties = { VerticalAlignment = Enum.VerticalAlignment.Top },
		},
		{
			tag = "align-y-center",
			pseudo = "UIListLayout",
			properties = { VerticalAlignment = Enum.VerticalAlignment.Center },
		},
		{
			tag = "align-y-bottom",
			pseudo = "UIListLayout",
			properties = { VerticalAlignment = Enum.VerticalAlignment.Bottom },
		},
	}

	local list3 = {
		{
			tag = "wrap",
			pseudo = "UIListLayout",
			properties = { Wraps = true },
		},

		{
			tag = "no-wrap",
			pseudo = "UIListLayout",
			properties = { Wraps = false },
		},
	}

	local list4 = {}

	local v = {
		none = Enum.UIFlexAlignment.None,
		fill = Enum.UIFlexAlignment.Fill,
		around = Enum.UIFlexAlignment.SpaceAround,
		between = Enum.UIFlexAlignment.SpaceBetween,
		evenly = Enum.UIFlexAlignment.SpaceEvenly,
	}

	for k, v2 in v do
		table.insert(list4, {
			tag = `flex-{k}`,
			pseudo = "UIListLayout",
			properties = {
				HorizontalFlex = v2,
				VerticalFlex = v2,
			},
		})

		table.insert(list4, {
			tag = `flex-x-{k}`,
			pseudo = "UIListLayout",
			properties = { HorizontalFlex = v2 },
		})

		table.insert(list4, {
			tag = `flex-y-{k}`,
			pseudo = "UIListLayout",
			properties = { VerticalFlex = v2 },
		})
	end

	local itemLineAlignments = {
		auto = Enum.ItemLineAlignment.Automatic,
		start = Enum.ItemLineAlignment.Start,
		center = Enum.ItemLineAlignment.Center,
		["end"] = Enum.ItemLineAlignment.End,
		stretch = Enum.ItemLineAlignment.Stretch,
	}

	local list5 = {}

	for k, itemLineAlignment in itemLineAlignments do
		table.insert(list5, {
			tag = `items-{k}`,
			pseudo = "UIListLayout",
			properties = { ItemLineAlignment = itemLineAlignment },
		})
	end

	return Dash.joinArrays(list, list2, list3, list4, list5)
end

local function FlexItemRules()
	local list = {
		{
			tag = "grow",
			pseudo = "UIFlexItem",
			properties = { FlexMode = Enum.UIFlexMode.Grow },
		},
		{
			tag = "shrink",
			pseudo = "UIFlexItem",
			properties = { FlexMode = Enum.UIFlexMode.Shrink },
		},
		{
			tag = "fill",
			pseudo = "UIFlexItem",
			properties = { FlexMode = Enum.UIFlexMode.Fill },
		},
		{
			tag = "no-flex",
			pseudo = "UIFlexItem",
			properties = { FlexMode = Enum.UIFlexMode.None },
		},
	}

	local list2 = { 1, 2, 3, 4, 5 }

	local list3 = {}
	local list4 = {}

	for k in list2 do
		table.insert(list3, {
			tag = `grow-{k}`,
			pseudo = "UIFlexItem",
			properties = {
				FlexMode = Enum.UIFlexMode.Custom,
				GrowRatio = k,
			},
		})
		table.insert(list4, {
			tag = `shrink-{k}`,
			pseudo = "UIFlexItem",
			properties = {
				FlexMode = Enum.UIFlexMode.Custom,
				ShrinkRatio = k,
			},
		})
	end

	local itemLineAlignments = {
		auto = Enum.ItemLineAlignment.Automatic,
		start = Enum.ItemLineAlignment.Start,
		center = Enum.ItemLineAlignment.Center,
		["end"] = Enum.ItemLineAlignment.End,
		stretch = Enum.ItemLineAlignment.Stretch,
	}

	local list5 = {}

	for k, itemLineAlignment in itemLineAlignments do
		table.insert(list5, {
			tag = `self-{k}`,
			pseudo = "UIFlexItem",
			properties = { ItemLineAlignment = itemLineAlignment },
		})
	end

	return Dash.joinArrays(list, list3, list4, list5)
end

local function TextRules()
	local result = {}

	local textXAlignments = {
		left = Enum.TextXAlignment.Left,
		center = Enum.TextXAlignment.Center,
		right = Enum.TextXAlignment.Right,
	}

	for k, textXAlignment in textXAlignments do
		table.insert(result, {
			tag = `text-align-x-{k}`,
			properties = { TextXAlignment = textXAlignment },
		})
	end

	local textYAlignments = {
		top = Enum.TextYAlignment.Top,
		center = Enum.TextYAlignment.Center,
		bottom = Enum.TextYAlignment.Bottom,
	}

	for k, textYAlignment in textYAlignments do
		table.insert(result, {
			tag = `text-align-y-{k}`,
			properties = { TextYAlignment = textYAlignment },
		})
	end

	local textTruncates = {
		none = Enum.TextTruncate.None,
		["end"] = Enum.TextTruncate.AtEnd,
		split = Enum.TextTruncate.SplitWord,
	}

	for k, textTruncate in textTruncates do
		table.insert(result, {
			tag = `text-truncate-{k}`,
			properties = { TextTruncate = textTruncate },
		})
	end

	table.insert(result, {
		tag = "text-wrap",
		properties = { TextWrapped = true },
	})

	table.insert(result, {
		tag = "text-no-wrap",
		properties = { TextWrapped = false },
	})

	return result
end

local function AutomaticSizeRules()
	local automaticSizes = {
		none = Enum.AutomaticSize.None,
		x = Enum.AutomaticSize.X,
		y = Enum.AutomaticSize.Y,
		xy = Enum.AutomaticSize.XY,
	}

	local result = {}

	for k, automaticSize in automaticSizes do
		table.insert(result, {
			tag = `auto-{k}`,
			properties = { AutomaticSize = automaticSize },
		})
	end

	return result
end

local function PositionRules()
	local result = {}
	local xScales = { left = 0, center = 0.5, right = 1 }
	local yScales = { top = 0, center = 0.5, bottom = 1 }

	for k, xScale in xScales do
		for k2, yScale in yScales do
			table.insert(result, {
				tag = `position-{k2}-{k}`,
				properties = {
					Position = UDim2.fromScale(xScale, yScale),
				},
			})
		end
	end
	return result
end

local function AnchorPointRules()
	local result = {}
	local v = { left = 0, center = 0.5, right = 1 }
	local v2 = { top = 0, center = 0.5, bottom = 1 }

	for k, x in v do
		for k2, y in v2 do
			table.insert(result, {
				tag = `anchor-{k2}-{k}`,
				properties = { AnchorPoint = Vector2.new(x, y) },
			})
		end
	end
	return result
end

local function ClipsDescendantRules()
	return {
		{
			tag = "clip",
			properties = { ClipsDescendants = true },
		},

		{
			tag = "no-clip",
			properties = { ClipsDescendants = false },
		},
	}
end

local function roundDecimals(p: number, p2: number): number -- 2 equivalent calls inferred from this helper
	local v = 10 ^ p2
	return math.round(p * v) / v
end

local function AspectRatioRules()
	local result = {}

	local list = { { 1, 1 }, { 5, 4 }, { 4, 3 }, { 3, 2 }, { 16, 9 }, { 2, 1 } }

	for _, item in list do
		table.insert(result, {
			tag = `aspect-{item[1]}-{item[2]}`,
			pseudo = "UIAspectRatioConstraint",
			properties = {
				AspectRatio = roundDecimals(item[1] / item[2], 3), -- inferred equivalent call
			},
		})

		if item[1] ~= item[2] then
			table.insert(result, {
				tag = `aspect-{item[2]}-{item[1]}`,
				pseudo = "UIAspectRatioConstraint",
				properties = {
					AspectRatio = roundDecimals(item[2] / item[1], 3), -- inferred equivalent call
				},
			})
		end
	end

	return result
end

local function rulesGenerator(gui, data)
	local colors = data.colors
	local variants = data.variants
	local gaps = data.gaps
	local gutters = data.gutters
	local radii = data.radii
	local sizes = data.sizes
	local strokes = data.strokes
	local typography = data.typography
	local paddings = data.paddings
	local margins = data.margins

	local joinedArrays = Dash.joinArrays(
		GuiObjectDefaultRules(),
		EngineDefaultBypassRules(),
		FlexItemRules(),
		TextRules(),
		AutomaticSizeRules(),
		PositionRules(),
		AnchorPointRules(),
		ClipsDescendantRules(),
		AspectRatioRules()
	)

	local joinedArrays2 = Dash.joinArrays(
		ListLayoutRules(),
		ListLayoutSpacingRules(gaps, gutters),
		CornerRules(radii), -- inferred equivalent call
		ShadowRules(gui), -- inferred equivalent call
		SizeRules(sizes),
		StrokeSizeRules(strokes),
		PaddingRules(paddings, margins)
	)

	local joinedArrays3 = Dash.joinArrays(
		DefaultColorRules(gui),
		DeprecatedColorRules(colors),
		BackgroundRules(colors, variants),
		StrokeRules(colors, variants),
		ContentRules(colors, variants)
	)

	local joinedArrays4 = Dash.joinArrays(
		DefaultFontRules(gui),
		DefaultSizeRules(typography["body-large"], gui.Config.Text.NominalScale),
		TypographyRules(typography, gui.Config.Text.NominalScale)
	)

	return joinedArrays, joinedArrays2, joinedArrays3, joinedArrays4
end

return { rulesGenerator = rulesGenerator }