local Markdown = script:FindFirstAncestor("Markdown")
local parent = Markdown.Parent

local MarkdownCore = require(parent.MarkdownCore)

local Types = require(Markdown.Types)
local processSoftBreaks = require(Markdown.Utils.processSoftBreaks)

local InlineEngineTag = MarkdownCore.Enums.InlineEngineTag

local font = Font.fromEnum(Enum.Font.BuilderSans)

local v = table.freeze({ name = InlineEngineTag.STRIKE })
local v2 = table.freeze({ name = InlineEngineTag.UNDERLINE })
local list = table.freeze({ v })
local list2 = table.freeze({ v2 })
local list3 = table.freeze({ v, v2 })

local function engineTags(data) -- 1 equivalent call inferred from this helper
	if data.strike and data.underline then
		return list3
	elseif data.strike then
		return list
	elseif data.underline then
		return list2
	end
	return nil
end

local function styledFont(p, data) -- 1 equivalent call inferred from this helper
	local v = p or font
	return Font.new(
		v.Family,
		if data.bold then Enum.FontWeight.Bold else v.Weight,
		if data.italic then Enum.FontStyle.Italic else v.Style
	)
end

local function text(p, p2, data, color, color2: Color3?)
	local state = {
		Text = processSoftBreaks(p2.text),
		fontStyle = { Font = styledFont(color, data), FontSize = data.textSize }, -- inferred equivalent call
		textStyle = { Color3 = color2, Transparency = data.transparency },
	}
	if data.selectable then
		return p.SelectableText(state)
	end
	state.EngineTags = engineTags(data) -- inferred equivalent call
	return p.Text(state)
end

local function link(data, hardBreaks, onActivated)
	local hardBreaks2 = {}
	for _, hardBreak in hardBreaks do
		if data.isElement(hardBreak) and hardBreak ~= data.HardBreak then
			table.insert(hardBreaks2, hardBreak)
		end
	end
	return data.Link({ onActivated = onActivated }, hardBreaks2)
end

local flag = false

local function image(guiObject, image2: string?, width: number, height: number, data)
	if data.tags ~= nil and not flag then
		flag = true
		warn("MarkdownViewer: imageStyles.tags isn't supported with RecycledInlineLayout and is ignored")
	end
	return guiObject.Image({
		Image = image2,
		Width = width,
		Height = height,
		ImageTransparency = data.transparency,
		BackgroundColor3 = data.backgroundColor3,
		BackgroundTransparency = data.backgroundTransparency,
		ScaleType = data.scaleType,
		ResampleMode = data.resampleMode,
	})
end

return {
	text = text,
	link = link,
	image = image,
}