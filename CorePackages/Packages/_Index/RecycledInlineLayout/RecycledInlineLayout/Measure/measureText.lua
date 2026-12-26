local RecycledInlineLayout = script:FindFirstAncestor("RecycledInlineLayout")
local parent = RecycledInlineLayout.Parent

local MarkdownCore = require(parent.MarkdownCore)

local TextService = game:GetService("TextService")

local dict = {}
local count = 0

local function fontKey(data): string -- 1 equivalent call inferred from this helper
	if data == nil then
		return ""
	end
	return `{data.Family}|{data.Weight.Value}|{data.Style.Value}`
end

local function approximate(text: string, y: number, flag: boolean?): Vector2
	if flag then
		text = string.gsub(string.gsub(text, "<[^>]*>", ""), "&#?%w+;", "x")
	end
	return Vector2.new((utf8.len(text) or #text) * y * 0.5, y)
end

local function measure(text: string, font, size: number, flag: boolean?)
	if MarkdownCore.Utils.isCli() then
		return approximate(text, size, flag)
	end
	local getTextBoundsParams = Instance.new("GetTextBoundsParams")
	getTextBoundsParams.Text = text
	getTextBoundsParams.Size = size
	getTextBoundsParams.RichText = flag == true
	if font ~= nil then
		getTextBoundsParams.Font = font
	end
	local success, textBoundsAsync = pcall(TextService.GetTextBoundsAsync, TextService, getTextBoundsParams)
	if success then
		return textBoundsAsync
	end
	getTextBoundsParams.RichText = false
	return TextService:GetTextBoundsAsync(getTextBoundsParams)
end

local function measureText(text: string, p, size: number, flag: boolean?)
	if typeof(p) == "EnumItem" then
		p = Font.fromEnum(p)
	end
	local text2 = `{size}|{if flag then 1 else 0}|{fontKey(p)}|{text}` -- inferred equivalent call
	local entry = dict[text2]
	if entry then
		return entry
	end
	if count >= 4096 then
		table.clear(dict)
		count = 0
	end
	local measured = measure(text, p, size, flag)
	dict[text2] = measured
	count += 1
	return measured
end

return measureText