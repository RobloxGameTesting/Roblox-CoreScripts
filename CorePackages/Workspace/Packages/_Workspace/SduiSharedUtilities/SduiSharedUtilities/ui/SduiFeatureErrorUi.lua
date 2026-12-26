local SduiSharedUtilities = script:FindFirstAncestor("SduiSharedUtilities")
local parent = SduiSharedUtilities.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local Text = Foundation.Text
local Button = Foundation.Button
local ButtonVariant = Foundation.Enums.ButtonVariant
local ButtonSize = Foundation.Enums.ButtonSize
local useTokens = Foundation.Hooks.useTokens
local useLocalization = require(parent.Localization).Hooks.useLocalization

local function SduiFeatureErrorUi(props)
	local tokens = useTokens()
	local localization = useLocalization({
		errorMessage = "Feature.Toast.NetworkingError.SomethingIsWrong",
		retryButtonText = "InGame.CommonUI.Button.Retry",
	})
	return React.createElement("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
	}, {
		Layout = React.createElement("UIListLayout", {
			SortOrder = Enum.SortOrder.LayoutOrder,
			FillDirection = Enum.FillDirection.Vertical,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, tokens.Gap.Large),
		}),
		ErrorText = React.createElement(Text, {
			tag = "auto-xy text-body-medium content-default text-align-x-center",
			Text = localization.errorMessage,
			LayoutOrder = 1,
		}),
		RetryButton = if props.onRetry
			then React.createElement(Button, {
				text = localization.retryButtonText,
				onActivated = props.onRetry,
				LayoutOrder = 2,
				size = ButtonSize.Medium,
				variant = ButtonVariant.Emphasis,
			})
			else nil,
	})
end

return SduiFeatureErrorUi