local GenericAbuseReporting = script:FindFirstAncestor("GenericAbuseReporting")
local parent = GenericAbuseReporting.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local Icon = Foundation.Icon
local Text = Foundation.Text
local View = Foundation.View
local ControlState = Foundation.Enums.ControlState
local IconSize = Foundation.Enums.IconSize
local useTokens = Foundation.Hooks.useTokens
local useLocalization = require(parent.Localization).Hooks.useLocalization

local FFlagPrefillPreciseSelectionChoices = require(parent.SharedFlags).FFlagPrefillPreciseSelectionChoices

local function SideModalDropdown(props)
	local tokens = useTokens()
	local state, setState = React.useState(false)
	local localization = useLocalization({ ChooseOne = "Feature.ReportAbuse.Label.ChooseOne" })

	local onStateChanged = React.useCallback(function(p)
		if p == ControlState.Hover then
			setState(true)
		else
			setState(false)
		end
	end, { setState })

	return React.createElement(View, {
		Size = if FFlagPrefillPreciseSelectionChoices then UDim2.new(1, 0, 0, 48) else UDim2.new(0, 0, 0, 48),
		tag = "auto-x radius-medium align-x-left align-y-center padding-xxsmall bg-shift-100",
		onStateChanged = onStateChanged,
		onActivated = props.onActivated,
		LayoutOrder = if FFlagPrefillPreciseSelectionChoices then props.layoutOrder else nil,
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
			Text = props.text or localization.ChooseOne,
			TextXAlignment = Enum.TextXAlignment.Left,
			Size = UDim2.new(1, -44, 1, 0),
			tag = "text-truncate-split padding-left-small",
			LayoutOrder = 0,
		}),
		IconContainer = React.createElement(
			View,
			{ tag = "auto-xy padding-right-small", LayoutOrder = 1 },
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