local Markdown = script:FindFirstAncestor("Markdown")

local parent = Markdown.Parent
local Foundation = require(parent.Foundation)
local React = require(parent.React)

local getRowContext = require(script.getRowContext)
local MarkdownTable = require(script.MarkdownTable)
local renderInline = require(Markdown.Components.NodeRenderers.renderInline)
local shouldUseTopPadding = require(Markdown.Utils.shouldUseTopPadding)
local TableAlignment = require(Markdown.Enums.TableAlignment)
local Types = require(Markdown.Types)

local View = Foundation.View
local useTokens = Foundation.Hooks.useTokens

local byAlignment = {
	[TableAlignment.Left] = Enum.HorizontalAlignment.Left,
	[TableAlignment.Center] = Enum.HorizontalAlignment.Center,
	[TableAlignment.Right] = Enum.HorizontalAlignment.Right,
}

local function renderTable(node, context)
	return React.createElement(View, {
		key = tostring(node.index),
		tag = "size-full-0 auto-y col",
		LayoutOrder = node.index,
	}, {
		UIPadding = shouldUseTopPadding(node) and React.createElement("UIPadding", {
			PaddingTop = UDim.new(0, 10),
		}),

		Table = React.createElement(MarkdownTable, {
			node = node,
			context = context,
		}),
	})
end

local function TableDivider(props)
	local tokens = useTokens()
	local standard = tokens.Stroke.Standard

	return React.createElement(View, {
		tag = "self-stretch",
		Size = if props.isVertical then UDim2.fromOffset(standard, 0) else UDim2.fromOffset(0, standard),
		backgroundStyle = tokens.Color.Stroke.Default,
		LayoutOrder = props.LayoutOrder,
	})
end

local function renderTableRowCells(node, context, ref, onAbsoluteSizeChanged)
	local result = context.processChildren(node, getRowContext(node, context))

	for i = 2, #node.children do
		table.insert(
			result,
			React.createElement(TableDivider, {
				key = `Divider{i}`,
				isVertical = true,
				LayoutOrder = i * 2 - 1,
			})
		)
	end

	return React.createElement(View, {
		tag = "auto-xy row items-start",
		onAbsoluteSizeChanged = onAbsoluteSizeChanged,
		LayoutOrder = 2,
		ref = ref,
	}, result)
end

local function TableRow(props)
	local node = props.node

	local flag = node.name == "TABLE_HEADER"
	local radiusmedium = node.index == props.context.tableRowCount

	local ref = React.useRef(nil)
	local state, setState = React.useState(Vector2.zero)
	local callback = React.useCallback(function(guiObject)
		setState(guiObject.AbsoluteSize)
	end, {})

	React.useLayoutEffect(function()
		if flag and ref.current then
			setState(ref.current.AbsoluteSize)
		end
	end, { flag })

	return React.createElement(View, {
		tag = "auto-xy col items-stretch",
		LayoutOrder = node.index,
	}, {
		Divider = if node.index > 1
			then React.createElement(TableDivider, {
				LayoutOrder = 1,
				isVertical = false,
			})
			else nil,

		Content = React.createElement(
			View,
			{ tag = "auto-xy", LayoutOrder = 2 },
			{
				Background = if flag
					then React.createElement(View, {
						tag = {
							["bg-shift-100"] = true,
							["radius-medium"] = radiusmedium,
							["radius-top-medium"] = not radiusmedium,
						},
						Size = UDim2.fromOffset(state.X, state.Y),
						ZIndex = 0,
					})
					else nil,

				Cells = renderTableRowCells(node, props.context, ref, if flag then callback else nil),
			}
		),
	})
end

local function renderTableRow(node, context)
	return React.createElement(TableRow, {
		key = tostring(node.index),
		node = node,
		context = context,
	})
end

local function renderTableCell(p, p2)
	local index = p.index or 1
	local tableColumnWidth = if p2.tableColumnWidths then p2.tableColumnWidths[index] else nil
	local alignment = p.attributes and p.attributes.alignment
	local tableCellPadding = p2.tableCellPadding or { x = 0, y = 0, text = 0 }

	return React.createElement(View, {
		key = tostring(index),
		tag = "auto-y",
		Size = UDim2.fromOffset(tableColumnWidth or 0, 0),
		LayoutOrder = index * 2,
	}, {
		UIPadding = React.createElement("UIPadding", {
			PaddingTop = UDim.new(0, tableCellPadding.y),
			PaddingBottom = UDim.new(0, tableCellPadding.y),
			PaddingLeft = UDim.new(0, tableCellPadding.x),
			PaddingRight = UDim.new(0, tableCellPadding.x),
		}),

		Text = React.createElement(
			View,
			{ tag = "size-full-0 auto-y" },
			{
				UIPadding = React.createElement("UIPadding", {
					PaddingTop = UDim.new(0, tableCellPadding.text),
					PaddingBottom = UDim.new(0, tableCellPadding.text),
				}),

				InlineLayout = renderInline(p, p2, if alignment then byAlignment[alignment] else nil),
			}
		),
	})
end

return {
	renderTable = renderTable,
	renderTableRow = renderTableRow,
	renderTableCell = renderTableCell,
}