local RecycledInlineLayout = script:FindFirstAncestor("RecycledInlineLayout")
local parent = RecycledInlineLayout.Parent

local MarkdownCore = require(parent.MarkdownCore)

local Escape = MarkdownCore.Utils.Escape

local function openTag(item): string
	local attributes = item.attributes
	if attributes == nil or next(attributes) == nil then
		return `<{item.name}>`
	end

	local keys = {}
	for key in attributes do
		table.insert(keys, key)
	end
	table.sort(keys)
	local texts = { item.name }
	for _, key in keys do
		local attribute = attributes[key]
		local text = string.find(attribute, '"', 1, true) and "'" or '"'
		table.insert(texts, `{key}={text}{attribute}{text}`)
	end
	return `<{table.concat(texts, " ")}>`
end

local function hasTags(list): boolean
	return list ~= nil and #list > 0
end

local function format(value: string, list)
	if list == nil or #list == 0 then
		return value
	end
	local escapedRichFormatting = Escape.escapeRichFormatting(value)
	for _, item in list do
		escapedRichFormatting = `{openTag(item)}{escapedRichFormatting}</{item.name}>`
	end
	return escapedRichFormatting
end

local function escape(p: string)
	return Escape.escapeRichFormatting(p)
end

return {
	format = format,
	hasTags = hasTags,
	escape = escape,
	openTag = openTag,
}