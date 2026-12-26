local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)

local Text = Foundation.Text
local View = Foundation.View
local useTokens = Foundation.Hooks.useTokens

local function hasChildren(children): boolean -- 1 equivalent call inferred from this helper
	if children == nil then
		return false
	end
	if typeof(children) ~= "table" then
		return true
	end
	for _, child in children do
		if child ~= nil then
			return true
		end
	end
	return false
end

local function SubagentStatus(props)
	local tokens = useTokens()
	local testId = props.testId or "subagent-status"
	local isDisabled = props.isDisabled == true
	local children = hasChildren(props.children) -- inferred equivalent call
	local background = tokens.Color.ActionStandard.Background
	local foreground = tokens.Color.ActionStandard.Foreground

	return React.createElement(View, {
		LayoutOrder = props.layoutOrder,
		backgroundStyle = background,
		cursor = {
			radius = UDim.new(0, tokens.Radius.Circle),
			offset = tokens.Size.Size_200,
			borderWidth = math.floor(tokens.Stroke.Thicker),
		},
		GroupTransparency = if isDisabled then 0.5 else 0,
		isDisabled = isDisabled,
		onActivated = props.onActivated,
		selection = {
			Selectable = not isDisabled,
		},
		tag = "row align-x-center align-y-center size-0-800 auto-x radius-circle clip",
		testId = testId,
	}, {
		Text = React.createElement(Text, {
			LayoutOrder = 1,
			Text = props.text,
			padding = {
				left = UDim.new(0, tokens.Padding.Medium),
				right = if children then nil else UDim.new(0, tokens.Padding.Medium),
			},
			tag = "shrink size-0-full auto-x text-label-medium text-truncate-end",
			textStyle = foreground,
			testId = `{testId}-text`,
		}),
		Trailing = if children
			then React.createElement(View, {
				LayoutOrder = 2,
				tag = "row align-x-center align-y-center auto-xy padding-left-small padding-right-medium",
				testId = `{testId}-trailing`,
			}, props.children)
			else nil,
	})
end

return React.memo(SubagentStatus)