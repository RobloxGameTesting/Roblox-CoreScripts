local RecycledInlineLayout = script:FindFirstAncestor("RecycledInlineLayout")
local parent = RecycledInlineLayout.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)
local Signals = require(parent.Signals)

local Toolkit = require(RecycledInlineLayout.Toolkit)

local TextLeaf = Toolkit.TextLeaf

local function clearSelection(current) -- 1 equivalent call inferred from this helper
	if current == nil then
		return
	end
	if current:IsFocused() then
		current:ReleaseFocus()
	end
	current.SelectionStart = -1
	current.CursorPosition = -1
end

local function SelectableTextView(props)
	local ref = React.useRef(nil)

	local recyclingAssignment = Toolkit.Utils.useRecyclingAssignment()
	React.useLayoutEffect(function()
		local v
		return Signals.createEffect(function(p)
			local result = recyclingAssignment(p)
			local key = if result then result.key else nil
			if key == nil or v ~= nil and key ~= v then
				clearSelection(ref.current) -- inferred equivalent call
			end
			v = key or v
		end)
	end, { recyclingAssignment })

	Toolkit.Utils.useTestId(props.testId, { ref })

	local props2 = TextLeaf.styleProps(props, Foundation.Hooks.useTokens())
	props2.BackgroundTransparency = 1
	props2.BorderSizePixel = 0
	props2.Size = UDim2.fromScale(1, 1)
	props2.Text = props.Text
	props2.TextEditable = false
	props2.ClearTextOnFocus = false
	props2.TextWrapped = false
	props2.RichText = false
	props2.ref = ref
	return React.createElement("TextBox", props2)
end

local selectableText, definition = Toolkit.defineLeaf({
	name = "SelectableText",
	view = React.memo(SelectableTextView),
	props = {
		Text = { layout = "split", delivery = "binding" },
		fontStyle = { layout = "measure", delivery = "binding" },
		SplitBy = { layout = "measure", delivery = "binding" },
		textStyle = { layout = "none", delivery = "binding" },
	},
	measure = TextLeaf.measure,
	split = TextLeaf.split,
	canForceSplit = true,
	trimStart = TextLeaf.trimStart,
	trimEnd = TextLeaf.trimEnd,
})

return {
	SelectableText = selectableText,
	definition = definition,
}