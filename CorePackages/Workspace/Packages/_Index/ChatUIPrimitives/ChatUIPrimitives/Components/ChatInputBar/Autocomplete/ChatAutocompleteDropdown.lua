local ChatUIPrimitives = script:FindFirstAncestor("ChatUIPrimitives")
local parent = ChatUIPrimitives.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)

local useMenuItemCursor = require(script.Parent.useMenuItemCursor)

local defineFastInt = game:DefineFastInt("ChatAutocompleteMaxVisibleEntries", 3)

local function ChatAutocompleteDropdown(props)
	local tokens = Foundation.Hooks.useTokens()
	local cursor = useMenuItemCursor()
	local ref = React.useRef(nil)

	local state, setState = React.useState(0)
	React.useEffect(function()
		local current = props.anchorRef.current
		if not current or not current:IsA("GuiObject") then
			return
		end
		setState(current.AbsoluteSize.X)
		local absoluteSizeChangedConnection = current:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
			setState(current.AbsoluteSize.X)
		end)
		return function()
			absoluteSizeChangedConnection:Disconnect()
		end
	end, { props.anchorRef })

	local xxSmall = tokens.Padding.XXSmall
	React.useEffect(function()
		local current = ref.current
		if not current or not props.isOpen or props.keyboardIndex < 1 then
			return
		end
		local y = (props.keyboardIndex - 1) * (40 + xxSmall)
		local v = y + 40
		local y2 = current.AbsoluteWindowSize.Y
		local y3 = current.CanvasPosition.Y
		if v > y3 + y2 then
			current.CanvasPosition = Vector2.new(0, v - y2)
		elseif y < y3 then
			current.CanvasPosition = Vector2.new(0, y)
		end
	end, { props.keyboardIndex, props.isOpen, xxSmall })

	local children = React.useMemo(
		function()
			local children = {}
			if not props.isOpen or not props.renderEntry then
				return children
			end
			local renderEntry = props.renderEntry
			for layoutOrder, result in props.results do
				local flag = layoutOrder == props.selectedIndex

				children["entry_" .. tostring(layoutOrder)] = React.createElement(Foundation.View, {
					Size = UDim2.new(1, 0, 0, 40),
					LayoutOrder = layoutOrder,
					cornerRadius = UDim.new(0, tokens.Radius.Medium),
					backgroundStyle = if flag then tokens.Color.ActionSoftEmphasis.Background else nil,

					stateLayer = { affordance = Foundation.Enums.StateLayerAffordance.None },

					selection = { Selectable = true },
					cursor = cursor,
					padding = {
						left = UDim.new(0, 12),
						right = UDim.new(0, 12),
						top = UDim.new(0, 10),
						bottom = UDim.new(0, 10),
					},
					onActivated = function()
						props.onSelect(layoutOrder)
					end,
					onStateChanged = function(kind: string)
						if kind == "Hover" then
							props.onHover(layoutOrder)
						end
					end,
				}, { content = renderEntry(result, flag) })
			end
			return children
		end,
		{
			props.isOpen,
			props.results,
			props.selectedIndex,
			props.renderEntry,
			props.onSelect,
			props.onHover,
			cursor,
			tokens,
		}
	)

	local min = math.min(#props.results, defineFastInt)
	local flag = defineFastInt < #props.results

	local yOffset
	if not props.isOpen then
		yOffset = 0
	elseif flag then
		yOffset = min * 40 + min * xxSmall + 20
	else
		yOffset = min * 40 + math.max(0, min - 1) * xxSmall
	end

	local state2 = if state > 0 then state else 280

	return React.createElement(Foundation.Popover.Root, { isOpen = props.isOpen }, {
		Anchor = React.createElement(Foundation.Popover.Anchor, { anchorRef = props.anchorRef }),
		Content = React.createElement(
			Foundation.Popover.Content,
			{
				side = {
					position = props.side or Foundation.Enums.PopoverSide.Top,
					offset = 0,
				},
				align = Foundation.Enums.PopoverAlign.Center,
				hasArrow = false,

				backgroundStyle = tokens.Color.Surface.Surface_200,
				radius = Foundation.Enums.Radius.Medium,
				onPressedOutside = props.onDismiss,
			},
			React.createElement(Foundation.View, {
				tag = "padding-small",

				Size = UDim2.fromOffset(state2, yOffset + 16),
			}, {
				scrollView = React.createElement(Foundation.ScrollView, {
					Size = UDim2.new(1, 0, 0, yOffset),
					scrollingFrameRef = ref,
					scroll = {
						AutomaticCanvasSize = Enum.AutomaticSize.Y,
						CanvasSize = UDim2.fromScale(0, 0),

						scrollBarVisibility = Foundation.Enums.Visibility.Always,
						VerticalScrollBarInset = Enum.ScrollBarInset.Always,
					},
				}, {
					list = React.createElement(Foundation.View, {
						tag = "col gap-xxsmall auto-y",
						Size = UDim2.fromScale(1, 0),
					}, children),
				}),
			})
		),
	})
end

return (React.memo(ChatAutocompleteDropdown))