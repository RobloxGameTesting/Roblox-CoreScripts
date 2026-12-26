local parent = script:FindFirstAncestor("Components").Parent
local parent2 = parent.Parent
local Foundation = require(parent2.Foundation)

local React = require(parent2.React)

local useCallback = React.useCallback
local useRef = React.useRef
local useState = React.useState
local useEffect = React.useEffect

local Dash = require(parent2.Dash)
local map = Dash.map

local RenderableInlineElement = require(parent.Components.InlineLayout.InlineLayoutElements.RenderableInlineElement)
local HardBreakElement = require(parent.Components.InlineLayout.InlineLayoutElements.HardBreakElement)
local HoverContext = require(parent.Components.InlineLayout.InlineLayoutElements.HoverContext)
local renderInMeasuredFrame = require(parent.Utils.renderInMeasuredFrame)
local MarkdownCore = require(parent2.MarkdownCore)
local View = Foundation.View

local Flags = MarkdownCore.Flags

local defineFastFlag = game:DefineFastFlag("FFlagDebugInlineLayout", false)

local function layoutElements(elements, x: number)
	if #elements == 0 then
		return {}
	end

	local v = if Flags.FFlagMarkdownAssistantParity then #elements * 4 + 100 else 100

	local list = {}
	local list2 = {}
	local v2 = x
	local v3
	local i = 1
	local count = 0

	local flag = false

	local function flushRow() -- 2 equivalent calls inferred from this helper
		table.insert(list, list2)
		list2 = {}
		v2 = x
	end

	while (i <= #elements or v3) and count < v do
		local v4 = v3 or elements[i]

		if v4 == HardBreakElement then
			i += 1
			flushRow() -- inferred equivalent call
			flag = false
		else
			if #list2 == 0 and flag and v4.trimStart then
				local trimmedStart = v4:trimStart()
				if trimmedStart == nil then
					v3 = nil
					i += 1
					count += 1
					continue
				end
				v4 = trimmedStart
			end

			local width = v4:getWidth()

			local len = #list2

			if width <= v2 then
				table.insert(
					list2,
					renderInMeasuredFrame(v4:render(i, len), width, len)
				)

				v2 -= width
				v3 = nil
				i += 1
			else
				local parts, v5 = v4:split(v2)

				if v2 >= parts:getWidth() then
					table.insert(
						list2,
						renderInMeasuredFrame(parts:render(i, len), parts:getWidth(), len)
					)

					v3 = v5
				elseif #list2 == 0 then
					if v4.canForceSplit then
						parts, v5 = v4:split(v2, true)
					end
					table.insert(
						list2,
						renderInMeasuredFrame(
							parts:render(i, len),
							parts:getWidth(),
							len
						)
					)

					v3 = v5
				else
					v3 = v4
				end

				if Flags.FFlagMarkdownAssistantParity and v3 == nil then
					i += 1
				end
				flushRow() -- inferred equivalent call
				flag = true
			end
			count += 1
		end
	end
	if count == v and defineFastFlag then
		warn(
			"InlineLayout: trying to wrap text across multiple lines and iterations cap is reached. Layout may be imperfect",
			`Desired width: {x}, elements: {#elements}`,
			debug.traceback()
		)
	end

	if #list2 > 0 then
		table.insert(list, list2)
	end
	return map(list, function(children, layoutOrder)
		return React.createElement(View, {
			tag = "auto-xy row align-x-left",
			key = tostring(layoutOrder),
			LayoutOrder = layoutOrder,
		}, children)
	end)
end

local function InlineLayout(props)
	local ref = useRef(nil)
	local tokens = Foundation.Hooks.useTokens()
	local state, setState = useState({})

	local onAbsoluteSizeChanged = useCallback(function()
		if ref.current == nil then
			return
		end
		if ref.current.AbsoluteSize.X == 0 then
			return
		end
		setState(layoutElements(props.Elements, ref.current.AbsoluteSize.X))
	end, { props.Elements })

	useEffect(onAbsoluteSizeChanged, { onAbsoluteSizeChanged })

	return React.createElement(
		HoverContext.Provider,
		nil,
		React.createElement(View, {
			onAbsoluteSizeChanged = onAbsoluteSizeChanged,
			ref = ref,
			tag = "size-full-0 auto-y",
			layout = {
				FillDirection = Enum.FillDirection.Vertical,
				HorizontalAlignment = props.HorizontalAlignment or Enum.HorizontalAlignment.Left,
				Padding = props.VerticalPadding or UDim.new(0, tokens.Gap.Small),
			},
		}, state)
	)
end

return InlineLayout