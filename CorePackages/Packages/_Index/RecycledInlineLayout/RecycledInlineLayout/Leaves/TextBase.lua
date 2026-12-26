local RecycledInlineLayout = script:FindFirstAncestor("RecycledInlineLayout")
local parent = RecycledInlineLayout.Parent

local React = require(parent.React)

local RichText = require(RecycledInlineLayout.Utils.RichText)
local SplitText = require(RecycledInlineLayout.Utils.SplitText)
local Types = require(RecycledInlineLayout.Types)
local getFontFace = require(RecycledInlineLayout.Utils.getFontFace)

local function fontSizeOf(p) -- 4 equivalent calls inferred from this helper
	return if p.fontStyle and p.fontStyle.FontSize then p.fontStyle.FontSize else 16
end

local function measureString(p, p2: string, p3)
	local fontFace = getFontFace(p.fontStyle)
	local fontSize = fontSizeOf(p) -- inferred equivalent call
	if RichText.hasTags(p.EngineTags) then
		return p3.measureText(RichText.format(p2, p.EngineTags), fontFace, fontSize, true)
	end
	return p3.measureText(p2, fontFace, fontSize)
end

local function measure(guiObject, p) -- 1 equivalent call inferred from this helper
	return measureString(guiObject, guiObject.Text or "", p)
end

local function foundationTextPadding(fontStyle, tokens) -- 1 equivalent call inferred from this helper
	local v
	if fontStyle and fontStyle.FontSize and fontStyle.LineHeight then
		v = fontStyle
	else
		v = tokens and tokens.Typography and tokens.Typography.BodyLarge
	end
	if v == nil or v.FontSize == nil or v.LineHeight == nil then
		return 0
	end
	return v.FontSize * (v.LineHeight - 1) / 2
end

local function withFoundationPadding(vector: Vector2, fontStyle, p): Vector2 -- 1 equivalent call inferred from this helper
	return vector + Vector2.new(0, foundationTextPadding(fontStyle, p.tokens) * 2) -- inferred equivalent call
end

local function measureFoundationText(guiObject, p)
	return withFoundationPadding(measure(guiObject, p), guiObject.fontStyle, p) -- inferred equivalent call
end

local function withText(p, text: string) -- 4 equivalent calls inferred from this helper
	local clone = table.clone(p)
	clone.Text = text
	return clone
end

local function split(p, p2: number, flag: boolean, p3)
	local v = if flag then SplitText.SplitBy.Symbol else p.SplitBy or SplitText.SplitBy.Word

	local parts, text = SplitText.split(v, function(p4)
		return measureString(p, p4, p3).X
	end, p.Text or "", p2)
	if text == nil then
		return p, nil
	end

	return withText(p, parts), withText(p, text) -- inferred equivalent call
end

local function trimStart(guiObject)
	local text = guiObject.Text or ""
	local text2 = string.gsub(text, "^%s+", "")
	if text2 == "" then
		return nil
	end
	if text2 == text then return guiObject end

	return withText(guiObject, text2) -- inferred equivalent call
end

local function trimEnd(guiObject)
	local text = guiObject.Text or ""
	local text2 = string.gsub(text, "%s+$", "")
	if text2 == text then return guiObject end

	return withText(guiObject, text2) -- inferred equivalent call
end

local font = Font.fromEnum(Enum.Font.BuilderSans)

local function withDefaultColor(textStyle, p) -- 2 equivalent calls inferred from this helper
	local default = p.Color.Content.Default
	return textStyle:map(function(value)
		return {
			Color3 = if value and value.Color3 ~= nil then value.Color3 else default.Color3,
			Transparency = if value and value.Transparency ~= nil then value.Transparency else default.Transparency,
		}
	end)
end

local function fontFaceOf(fontStyle) -- 2 equivalent calls inferred from this helper
	return fontStyle:map(function(value)
		return getFontFace(value) or font
	end)
end

local function fontSizeBinding(fontStyle) -- 2 equivalent calls inferred from this helper
	return fontStyle:map(function(value)
		return if value and value.FontSize then value.FontSize else 16
	end)
end

local function styleProps(props, p)
	local fontStyle = props.fontStyle
	local result = withDefaultColor(props.textStyle, p) -- inferred equivalent call
	return {
		TextColor3 = result:map(function(value)
			return value.Color3
		end),
		TextTransparency = result:map(function(value)
			return value.Transparency
		end),
		FontFace = fontFaceOf(fontStyle), -- inferred equivalent call
		TextSize = fontSizeBinding(fontStyle), -- inferred equivalent call
		LineHeight = fontStyle:map(function(value)
			return if value and value.LineHeight then value.LineHeight else 1
		end),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
	}
end

local function foundationProps(props, p)
	local fontStyle = props.fontStyle
	return {
		fontStyle = { Font = fontFaceOf(fontStyle), FontSize = fontSizeBinding(fontStyle) }, -- inferred equivalent call
		textStyle = withDefaultColor(props.textStyle, p), -- inferred equivalent call
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
	}
end

local function useLineHeight(object)
	local ref = React.useRef(nil)
	React.useLayoutEffect(function()
		local function apply(value) -- 1 equivalent call inferred from this helper
			local current = ref.current
			if current ~= nil then
				current.LineHeight = if value and value.LineHeight then value.LineHeight else 1
			end
		end
		apply(object:getValue()) -- inferred equivalent call
		return React.__subscribeToBinding(object, apply)
	end, { object })
	return ref
end

local function lineHeightOf(p)
	return if p.fontStyle and p.fontStyle.LineHeight then p.fontStyle.LineHeight else 1
end

local function colorHex(color: Color3): string -- 2 equivalent calls inferred from this helper
	return string.format(
		"#%02X%02X%02X",
		math.round(color.R * 255),
		math.round(color.G * 255),
		math.round(color.B * 255)
	)
end

local function strokeTag(strokeStyle, strokeThickness: number?)
	if strokeStyle == nil then
		return nil
	end
	local attributes = {
		thickness = tostring(strokeThickness or 1),
		transparency = tostring(strokeStyle.Transparency or 0),
	}
	if strokeStyle.Color3 ~= nil then
		attributes.color = colorHex(strokeStyle.Color3) -- inferred equivalent call
	end
	return { name = "stroke", attributes = attributes }
end

local function content(text: string, engineTags, p)
	local v = if RichText.hasTags(engineTags) then RichText.format(text, engineTags) else RichText.escape(text)
	if p ~= nil then
		v = `{RichText.openTag(p)}{v}</stroke>`
	end
	return v
end

local function markup(data, data2)
	local v = if data2.strokeStyle == nil then strokeTag(data.strokeStyle, data.strokeThickness) else nil
	local result = content(data.Text or "", data.EngineTags, v)

	local fontFace = getFontFace(data.fontStyle) or font
	local fontFace2 = getFontFace(data2.fontStyle) or font
	if fontFace.Style == Enum.FontStyle.Italic and fontFace2.Style ~= Enum.FontStyle.Italic then
		result = `<i>{result}</i>`
	end

	local attributes = {}
	if fontFace.Family ~= fontFace2.Family then
		attributes.family = fontFace.Family
	end
	if fontFace.Weight ~= fontFace2.Weight then
		attributes.weight = tostring(fontFace.Weight.Value)
	end
	if fontSizeOf(data) ~= fontSizeOf(data2) then -- inferred equivalent call
		attributes.size = tostring(fontSizeOf(data)) -- inferred equivalent call
	end
	local textStyle = data.textStyle or {}
	local textStyle2 = data2.textStyle or {}

	if textStyle.Color3 ~= nil and textStyle.Color3 ~= textStyle2.Color3 then
		attributes.color = colorHex(textStyle.Color3) -- inferred equivalent call
	end
	local transparency = textStyle.Transparency or 0
	if transparency ~= (textStyle2.Transparency or 0) then
		attributes.transparency = tostring(transparency)
	end
	if next(attributes) ~= nil then
		result = `{RichText.openTag({ name = "font", attributes = attributes })}{result}</font>`
	end
	return result
end

local function isItalic(item): boolean -- 1 equivalent call inferred from this helper
	return (getFontFace(item.fontStyle) or font).Style == Enum.FontStyle.Italic
end

local function hasColor(item): boolean -- 1 equivalent call inferred from this helper
	return item.textStyle ~= nil and item.textStyle.Color3 ~= nil
end

local function firstWhere(list, predicate)
	for _, item in list do
		if predicate(item) then
			return item
		end
	end
	return list[1]
end

local function base(list)
	local found = false

	local function fn(item): boolean -- 1 equivalent call inferred from this helper
		return not isItalic(item) -- inferred equivalent call
	end

	local fontStyle
	for _, item in list do
		if fn(item) then -- inferred equivalent call
			fontStyle = item
			found = true
			break
		end
	end

	if not found then
		fontStyle = list[1]
	end

	local found2 = false
	fontStyle = fontStyle.fontStyle
	local function fn2(item): boolean -- 1 equivalent call inferred from this helper
		return not hasColor(item) -- inferred equivalent call
	end

	local textStyle
	for _, item in list do
		if fn2(item) then -- inferred equivalent call
			textStyle = item
			found2 = true
			break
		end
	end

	if not found2 then
		textStyle = list[1]
	end

	textStyle = textStyle.textStyle
	local v = {
		fontStyle = fontStyle,
		textStyle = textStyle,
		strokeStyle = list[1].strokeStyle,
		strokeThickness = list[1].strokeThickness,
	}
	return v
end

local function createMerge(label)
	return {
		canMerge = function(): boolean
			return true
		end,
		labelKey = lineHeightOf,
		markup = markup,
		base = base,
		sharedOnly = { "strokeStyle", "strokeThickness" },
		label = label,
	}
end

return {
	createMerge = createMerge,
	measure = measure,
	measureFoundationText = measureFoundationText,
	withFoundationPadding = withFoundationPadding,
	split = split,
	trimStart = trimStart,
	trimEnd = trimEnd,
	styleProps = styleProps,
	foundationProps = foundationProps,
	useLineHeight = useLineHeight,
}