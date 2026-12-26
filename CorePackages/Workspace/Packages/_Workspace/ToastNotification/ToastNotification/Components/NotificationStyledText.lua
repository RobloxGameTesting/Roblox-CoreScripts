local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local dependencies = require(parent2.dependencies)
local UIBlox = dependencies.UIBlox
local useStyle = UIBlox.Core.Style.useStyle
local kind = require(parent2.type)

local React = dependencies.React
local Foundation = require(parent3.Foundation)

local functions = {
	highlight = function(p: string): string
		return "<b>" .. p .. "</b>"
	end,
}

local function formatString(text)
	local text2 = text.text
	local styledElements = text.styledElements

	local list = {
		{
			Position = 0,
			ReferenceCount = 0,
			Format = "highlight",
		},
		{
			Position = #text.text,
			ReferenceCount = 0,
			Format = "highlight",
		},
	}
	if styledElements then
		for _, styledElement in pairs(styledElements) do
			table.insert(list, {
				Position = styledElement.offset,
				ReferenceCount = 1,
				Format = styledElement.styledElementType,
			})
			table.insert(list, {
				Position = styledElement.offset + styledElement.length,
				ReferenceCount = -1,
				Format = styledElement.styledElementType,
			})
		end
	end
	table.sort(list, function(a, b)
		return a.Position < b.Position
	end)

	local dict = {}
	for k in pairs(functions) do
		dict[k] = 0
	end

	local text3 = ""
	for i = 1, #list - 1 do
		local item = list[i]
		local item2 = list[i + 1]
		if item.Format then
			dict[item.Format] += item.ReferenceCount
		end
		if item.Position == item2.Position then
			continue
		end
		local text4 = text2:sub(item.Position + 1, item2.Position)
		for k, fn in pairs(functions) do
			if dict[k] > 0 then
				text4 = fn(text4)
			end
		end
		text3 ..= text4
	end

	return text3
end

return function(props)
	local style = useStyle()
	local text = if props.Text then formatString(props.Text) else ""

	return React.createElement("TextLabel", {
		RichText = true,
		Text = text,
		BackgroundTransparency = 1,

		TextColor3 = props.TextColor3 or style.Theme.TextDefault.Color,
		TextTransparency = props.TextTransparency or style.Theme.TextDefault.Transparency,
		Font = if props.FontFace then nil else props.Font or style.Font.Body.Font,
		FontFace = props.FontFace,

		AutomaticSize = props.AutomaticSize,
		Size = props.Size,
		TextSize = props.TextSize,
		Position = props.Position,
		AnchorPoint = props.AnchorPoint,
		TextXAlignment = props.TextXAlignment,
		TextTruncate = Enum.TextTruncate.AtEnd,
		TextWrapped = true,
		[React.Tag] = props.testTag,
	}, {
		UISizeConstraint =
			if props.MaxSize then React.createElement("UISizeConstraint", {
				MaxSize = props.MaxSize,
			}) else nil,
	})
end