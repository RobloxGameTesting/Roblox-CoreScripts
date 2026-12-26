local Markdown = script:FindFirstAncestor("Markdown")
local parent = Markdown.Parent
local Dash = require(parent.Dash)
local Types = require(Markdown.Types)
local InlineLayout = require(parent.InlineLayout)
local inlineEngineTag = require(parent.MarkdownCore).Enums.InlineEngineTag

local function getCodeTextStyles(p)
	return Dash.joinDeep(p.textStyles, p.codeStyles)
end

local function getBaseTextElementEngineTags(data)
	if not data then
		return nil
	end

	local list = {}
	if data.bold then
		table.insert(list, {
			name = inlineEngineTag.BOLD,
			attributes = {},
		})
	end
	if data.italic then
		table.insert(list, {
			name = inlineEngineTag.ITALIC,
			attributes = {},
		})
	end
	if data.strike then
		table.insert(list, {
			name = inlineEngineTag.STRIKE,
			attributes = {},
		})
	end
	if data.color then
		table.insert(list, {
			name = inlineEngineTag.FONT,
			attributes = { color = data.color },
		})
	end

	if data.underline then
		table.insert(list, {
			name = inlineEngineTag.UNDERLINE,
			attributes = {},
		})
	end
	return list
end

local function normalizeStyleFont(p)
	if not p then
		return p
	end

	local omit = Dash.omit(p, { "font" })
	if omit.fontFace == nil and p.font ~= nil then
		omit.fontFace = if typeof(p.font) == "Font" then p.font else Font.fromEnum(p.font)
	end
	return omit
end

return {
	getCodeTextStyles = getCodeTextStyles,
	getBaseTextElementEngineTags = getBaseTextElementEngineTags,
	normalizeStyleFont = normalizeStyleFont,
}