local Markdown = script:FindFirstAncestor("Markdown")

local parent = Markdown.Parent
local Dash = require(parent.Dash)
local Foundation = require(parent.Foundation)
local React = require(parent.React)

local columnWidths = require(script.Parent.columnWidths)
local mergeContexts = require(Markdown.Utils.mergeContexts)
local Types = require(Markdown.Types)

local ScrollView = Foundation.ScrollView
local View = Foundation.View
local useTokens = Foundation.Hooks.useTokens

local function getTableContext(context)
	return mergeContexts(context, {
		textStyles = { textTags = "text-body-medium content-default" },
	})
end

local function getColumnCount(node) -- 1 equivalent call inferred from this helper
	local child = node.children[1]
	return if child then #child.children else 0
end

local function getCellPadding(tableContext, tokens)
	local textSize = tableContext.textStyles.textSize or tokens.Typography.BodyMedium.FontSize
	local ratio = textSize / tokens.Typography.BodyMedium.FontSize
	return {
		x = math.round(tokens.Padding.XLarge * ratio),
		y = math.round(tokens.Padding.Medium * ratio),
		text = math.round(tokens.Padding.XXSmall * ratio),
	}
end

local function MarkdownTable(props)
	local tokens = useTokens()

	local state, setState = React.useState(0)
	local state2, setState2 = React.useState(nil)
	local ref = React.useRef(nil)

	local tableContext = React.useMemo(function()
		return getTableContext(props.context)
	end, { props.context })

	React.useEffect(function()
		local current = ref.current or columnWidths.createWidthCache()
		ref.current = current
		local columnContentWidths = columnWidths.measureColumnContentWidths(props.node, tableContext, current)
		setState2(function(p)
			if p and Dash.shallowEqual(p, columnContentWidths) then
				return p
			end

			return columnContentWidths
		end)
	end, { props.node, tableContext })

	local onAbsoluteSizeChanged = React.useCallback(function(guiObject)
		setState(guiObject.AbsoluteSize.X)
	end, {})

	local cellPadding = getCellPadding(tableContext, tokens)
	local columnCount = getColumnCount(props.node) -- inferred equivalent call
	local standard = math.ceil(tokens.Stroke.Standard)
	local product = math.max(columnCount - 1, 0) * tokens.Stroke.Standard
	local tableColumnWidths
	if state2 and state > 0 then
		tableColumnWidths = columnWidths.computeColumnWidths(
			columnWidths.fillUnmeasuredColumns(state2, columnCount),
			state - standard * 2 - product,
			cellPadding.x * 2
		)
	end

	local xOffset = if tableColumnWidths then Dash.sum(tableColumnWidths) + product + standard * 2 else 0
	local v = if state < xOffset then tokens.Size.Size_150 + tokens.Gap.XSmall else 0

	local scroll = React.useMemo(function()
		return {
			AutomaticSize = Enum.AutomaticSize.Y,
			CanvasSize = UDim2.fromOffset(xOffset, 0),
			ScrollingDirection = Enum.ScrollingDirection.X,
			scrollBarVisibility = Foundation.Enums.Visibility.Always,
		}
	end, { xOffset })

	return React.createElement(View, {
		tag = "size-full-0 auto-y",
		onAbsoluteSizeChanged = onAbsoluteSizeChanged,
	}, {
		ScrollView = React.createElement(ScrollView, {
			tag = "size-full-0 auto-y",
			scroll = scroll,
		}, {
			BorderInset = React.createElement(
				View,
				{ tag = "auto-xy" },
				{
					UIPadding = React.createElement("UIPadding", {
						PaddingTop = UDim.new(0, standard),
						PaddingBottom = UDim.new(0, standard + v),
						PaddingLeft = UDim.new(0, standard),
						PaddingRight = UDim.new(0, standard),
					}),

					Table = tableColumnWidths and React.createElement(
						View,
						{ tag = "auto-xy col gap-none radius-medium stroke-standard stroke-default" },
						tableContext.processChildren(
							props.node,
							mergeContexts(tableContext, {
								tableColumnWidths = tableColumnWidths,
								tableCellPadding = cellPadding,
								tableRowCount = #props.node.children,
							})
						)
					),
				}
			),
		}),
	})
end

return MarkdownTable