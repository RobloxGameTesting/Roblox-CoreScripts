local RecycledInlineLayout = script:FindFirstAncestor("RecycledInlineLayout")
local parent = RecycledInlineLayout.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)

local Toolkit = require(RecycledInlineLayout.Toolkit)

local function LinkDecorationView(props)
	local setSpanState = props.setSpanState
	local hover = Foundation.Hooks.useTokens().Color.State.Hover

	local ref = React.useRef(0)

	local callback = React.useCallback(function()
		ref.current += 1
		setSpanState("hovered", true)
	end, { setSpanState })
	local callback2 = React.useCallback(function()
		ref.current = math.max(ref.current - 1, 0)
		setSpanState("hovered", ref.current > 0)
	end, { setSpanState })

	local current = React.useRef({}).current
	for i = #current + 1, props.rowCapacity or 1 do
		current[i] = React.createRef()
	end
	Toolkit.Utils.useTestId(
		props.testId,
		current,
		props.rows:map(function(list)
			return if list then #list else 0
		end)
	)

	local backgroundTransparency = props.spanState.hovered:map(function(value)
		return if value then hover.Transparency else 1
	end)
	local children = {}
	for i = 1, props.rowCapacity or 1 do
		local mapped = props.rows:map(function(list)
			return list and list[i]
		end)
		children[`Row{i}`] = React.createElement("TextButton", {
			ref = current[i],
			Text = "",
			AutoButtonColor = false,
			BorderSizePixel = 0,
			BackgroundColor3 = hover.Color3,
			BackgroundTransparency = backgroundTransparency,
			Visible = mapped:map(function(value)
				return value ~= nil
			end),
			Position = mapped:map(function(value)
				return if value then UDim2.fromOffset(value.position.X, value.position.Y) else UDim2.new()
			end),
			Size = mapped:map(function(value)
				return if value then UDim2.fromOffset(value.size.X, value.size.Y) else UDim2.new()
			end),
			[React.Event.Activated] = props.onActivated,
			[React.Event.MouseEnter] = callback,
			[React.Event.MouseLeave] = callback2,
		})
	end
	return React.createElement("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
	}, children)
end

local defineDecoration = Toolkit.defineDecoration({
	name = "LinkDecoration",
	view = React.memo(LinkDecorationView),
})

local link, definition = Toolkit.defineSpan({
	name = "Link",
	props = {
		onActivated = { layout = "none", delivery = "callback" },
		textStyle = { layout = "none", delivery = "binding" },
	},
	inherit = { "textStyle" },
	state = { hovered = false },
	decoration = defineDecoration,
})

return {
	Link = link,
	LinkDecoration = defineDecoration,
	definition = definition,
}