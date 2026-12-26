local GameFilters = script:FindFirstAncestor("GameFilters")

local parent = GameFilters.Parent
local Foundation = require(parent.Foundation)
local React = require(parent.React)
local UIBlox = require(parent.UIBlox)
local Button = UIBlox.App.Button.Button
local ButtonType = UIBlox.App.Button.Enum.ButtonType

local useLocalization = require(parent.Localization).Hooks.useLocalization
local useTokens = Foundation.Hooks.useTokens

local function FilterMenuActionBar(props)
	local tokens = useTokens()

	local surface_100 = tokens.Color.Surface.Surface_100

	local localization = useLocalization({ apply = "CommonUI.Messages.Action.Apply" })

	return React.createElement("Frame", {
		LayoutOrder = props.LayoutOrder,
		BackgroundTransparency = surface_100.Transparency,
		BackgroundColor3 = surface_100.Color3,
		BorderSizePixel = 0,
		Size = props.Size,
	}, {
		Corner = React.createElement("UICorner", {
			CornerRadius = UDim.new(0, tokens.Radius.Medium),
		}),
		Padding = React.createElement("UIPadding", {
			PaddingTop = UDim.new(0, tokens.Padding.XXLarge),
			PaddingBottom = UDim.new(0, tokens.Padding.XXLarge),
			PaddingLeft = UDim.new(0, tokens.Padding.XXLarge),
			PaddingRight = UDim.new(0, tokens.Padding.XXLarge),
		}),
		ApplyButton = React.createElement(Button, {
			buttonType = ButtonType.PrimaryContextual,
			size = UDim2.fromScale(1, 1),
			text = localization.apply,
			isDisabled = not props.applyEnabled,
			onActivated = props.onApply,
		}),
	})
end

return FilterMenuActionBar