local NotificationsCommon = script:FindFirstAncestor("NotificationsCommon")
local parent = NotificationsCommon.Parent
local parent2 = script.Parent
local parent3 = parent2.Parent
local dependencies = require(parent3.dependencies)
local UIBlox = dependencies.UIBlox
local useStyle = UIBlox.Core.Style.useStyle
local kind = require(parent3.type)
local Text = require(parent.AppCommonLib).Text

local React = dependencies.React
local Foundation = require(parent.Foundation)

local defineFastFlag = game:DefineFastFlag("EnableNotificationStyledTextUtf16Offsets", false)

local functions = {
	highlight = function(p: string): string
		return "<b>" .. p .. "</b>"
	end,
	warning = function(p: string): string
		return "<b>" .. p .. "</b>"
	end,
}

function utf8Sub(text: string, position: number, position2: number): string
	local result = utf8.offset(text, position)
	local result2 = utf8.offset(text, position2 + 1)
	if result == nil or result2 == nil then
		return string.sub(text, position, position2)
	end
	return string.sub(text, result, result2 - 1)
end

local function utf16IndexToCodepointIndex(text: string, p: number)
	local sum = 0
	local count = 0
	for _, v in utf8.codes(text) do
		if sum >= p then
			break
		end
		sum += v > 65535 and 2 or 1
		count += 1
	end
	return count
end

local function formatString(text)
	if not defineFastFlag then
		local text2 = text.text .. " "
		local styledElements = text.styledElements

		local list = {
			{
				Position = 0,
				ReferenceCount = 0,
				Format = "highlight",
			},
			{
				Position = utf8.len(text.text),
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
			local result = utf8Sub(text2, item.Position + 1, item2.Position)
			for k, fn in pairs(functions) do
				if dict[k] > 0 then
					result = fn(result)
				end
			end
			text3 ..= result
		end

		return Text.Trim(text3)
	end

	local text2 = text.text
	local position = utf8.len(text2)
	if position == nil then
		return text2
	end
	local styledElements = text.styledElements

	local list = {
		{
			Position = 0,
			ReferenceCount = 0,
			Format = "highlight",
		},
		{
			Position = position,
			ReferenceCount = 0,
			Format = "highlight",
		},
	}
	if styledElements then
		for _, styledElement in pairs(styledElements) do
			table.insert(list, {
				Position = utf16IndexToCodepointIndex(text2, styledElement.offset),
				ReferenceCount = 1,
				Format = styledElement.styledElementType,
			})
			table.insert(list, {
				Position = utf16IndexToCodepointIndex(text2, styledElement.offset + styledElement.length),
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
		local result = utf8Sub(text2, item.Position + 1, item2.Position)
		for k, fn in pairs(functions) do
			if dict[k] > 0 then
				result = fn(result)
			end
		end
		text3 ..= result
	end

	return Text.Trim(text3)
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
		TextWrapped = true,
		LayoutOrder = props.LayoutOrder,
	})
end