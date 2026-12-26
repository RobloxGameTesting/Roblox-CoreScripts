local AuthCommon = script:FindFirstAncestor("AuthCommon")
local parent = AuthCommon.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local Icon = Foundation.Icon
local Text = Foundation.Text
local View = Foundation.View
local ControlState = Foundation.Enums.ControlState
local IconSize = Foundation.Enums.IconSize
local useTokens = Foundation.Hooks.useTokens

local function SideModalDropdown(props)
	local tokens = useTokens()
	local state, setState = React.useState(false)
	local onStateChanged = React.useCallback(function(p)
		if p == ControlState.Hover then
			setState(true)
		else
			setState(false)
		end
	end, { setState })

	local height = props.height or 40

	local xScale = if props.fixSizeToParent then 1 else 0
	local hasChevronInset = props.chevronInset ~= nil
	local v = if hasChevronInset then tokens.Size.Size_900 + props.chevronInset else 40

	return React.createElement(View, {
		Size = UDim2.new(xScale, 0, 0, height),
		tag = {
			["auto-x"] = not props.fixSizeToParent,
			["radius-medium"] = true,
			["align-x-left"] = true,
			["align-y-center"] = true,
			["padding-xxsmall"] = not hasChevronInset,
			["padding-y-xxsmall"] = hasChevronInset,
			["padding-left-xxsmall"] = hasChevronInset,
			["bg-shift-100"] = true,
		},
		onStateChanged = onStateChanged,
		onActivated = props.onActivated,
		backgroundStyle = props.backgroundColorToken,
	}, {
		UIStroke = React.createElement("UIStroke", {
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			Color =
				if props.isDropdownError then tokens.Color.System.Alert.Color3 else tokens.Color.Stroke.Default.Color3,
			Transparency = if props.isDropdownError
				then tokens.Color.System.Alert.Transparency
				elseif state then tokens.Color.Stroke.Emphasis.Transparency
				else tokens.Color.Stroke.Default.Transparency,
			Thickness = tokens.Stroke.Standard,
		}),
		UIListLayout = React.createElement("UIListLayout", {
			HorizontalFlex = Enum.UIFlexAlignment.SpaceBetween,
			FillDirection = Enum.FillDirection.Horizontal,
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Center,
		}),
		Text = React.createElement(Text, {
			Text = props.text or "",
			TextXAlignment = Enum.TextXAlignment.Left,
			Size = UDim2.new(1, -v, 1, 0),
			tag = "text-truncate-split padding-left-small",
			LayoutOrder = 0,
		}),
		IconContainer = React.createElement(
			View,
			{
				tag = {
					["auto-xy"] = true,
					["padding-right-small"] = not hasChevronInset,
				},
				LayoutOrder = 1,
				padding = if hasChevronInset then {
					right = UDim.new(0, props.chevronInset),
				} else nil,
			},
			{
				Icon = React.createElement(Icon, {
					name = "icons/actions/truncationExpand",
					size = IconSize.Medium,
					LayoutOrder = 1,
				}),
			}
		),
	})
end

return SideModalDropdown