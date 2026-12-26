local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)

local MediaScrimType = require(Foundation.Enums.MediaScrimType)

local View = require(Foundation.Components.View)

local getTestIdTag = require(Foundation.Utility.getTestIdTag)
local useScrimGradientVariants = require(script.Parent.Parent.useScrimGradientVariants)
local useTokens = require(Foundation.Providers.Style.useTokens)

local function CardMediaScrim(props)
	local tokens = useTokens()
	local scrimGradientVariants = useScrimGradientVariants(tokens, props.scrimType)

	return React.createElement(View, {
		tag = props.tag,
		backgroundStyle = tokens.Color.Surface.Surface_0,
		testId = props.testId,
	}, {
		Gradient = React.createElement("UIGradient", {
			Rotation = scrimGradientVariants.rotation,
			Transparency = scrimGradientVariants.transparency,
			[React.Tag] = getTestIdTag(props.testId, "gradient"),
		}),
	})
end

return CardMediaScrim