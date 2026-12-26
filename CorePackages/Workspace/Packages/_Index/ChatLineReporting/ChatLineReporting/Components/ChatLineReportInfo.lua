local ChatLineReporting = script:FindFirstAncestor("ChatLineReporting")
local parent = ChatLineReporting.Parent

local React = require(parent.React)
local ReactOtter = require(parent.ReactOtter)
local Foundation = require(parent.Foundation)

local normalizeFontFace = Foundation.Utility.normalizeFontFace
local useLocalization = require(parent.Localization).Hooks.useLocalization
local useTokens = Foundation.Hooks.useTokens
local View = Foundation.View

local Constants = require(ChatLineReporting.Common.Constants)

local options = {
	stiffness = 400,
	damping = 40,
	mass = 1,
	restingPositionLimit = 0.5,
	restingVelocityLimit = 0.1,
}

local function ChatLineReportInfo(props)
	local tokens = useTokens()
	local state, setState = React.useState(false)

	local localization = useLocalization(Constants.ChatLineLocalizationKeys)

	React.useEffect(function()
		setState(props.visible)
	end, { props.visible })

	local animatedBinding, fn = ReactOtter.useAnimatedBinding(1, function() end)

	local result = React.useMemo(function()
		return if state then 0 else 1
	end, { state })

	React.useEffect(function()
		fn(ReactOtter.spring(result, options))
	end, { result })

	return React.createElement(
		"TextButton",
		{
			Active = animatedBinding:map(function(value)
				return value == 0
			end),
			AutoButtonColor = false,
			BorderSizePixel = 0,
			BackgroundTransparency = 1,
			Selectable = false,
			Size = UDim2.new(1, 0, 1, 0),
			Text = "",
			[React.Event.Activated] = function()
				setState(false)
			end,
			ZIndex = animatedBinding:map(function(value: number)
				return (1 - value) * 4
			end),
		},
		{
			InfoTextFrame = React.createElement("Frame", {
				AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundTransparency = 1,
				Size = animatedBinding:map(function(alpha: number)
					return UDim2.new(1, 0, 0, 60):Lerp(UDim2.new(1, 0, 0, 0), alpha)
				end),
				ClipsDescendants = true,
				ZIndex = 2,
			}, {
				InfoTextContainer = React.createElement(View, {
					Size = UDim2.new(1, 0, 1, -8),
					tag = "bg-over-media-0 radius-medium anchor-bottom-left position-bottom-left",
				}, {
					InfoText = React.createElement("TextLabel", {
						BackgroundTransparency = 1,
						FontFace = normalizeFontFace(tokens.Typography.BodySmall.Font),
						Text = localization.InfoTextKey,
						TextColor3 = tokens.Color.Content.Default.Color3,
						TextSize = tokens.Typography.BodySmall.FontSize,
						TextWrapped = true,
						Size = UDim2.new(1, 0, 1, 0),
					}),
				}),
			}),
		}
	)
end

return ChatLineReportInfo