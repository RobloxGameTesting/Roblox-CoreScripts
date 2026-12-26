local SduiSharedContent = script:FindFirstAncestor("SduiSharedContent")
local parent = SduiSharedContent.Parent

local React = require(parent.React)
local Cryo = require(parent.Cryo)
local SduiCompat = require(parent.SduiCompat)

local SduiText = require(script.Parent.SduiText)
local useShimmerText = require(script.Parent.useShimmerText)

local function SduiShimmerText(props)
	local shimmerText = useShimmerText({
		animationSpeed = props.animationSpeed,
		children = props.children,
		gradientOffset = props.gradientOffset,
		isShimmerEnabled = props.isShimmerEnabled,

		textStyle = props.textStyle,
	})
	local props2 = React.useMemo(function()
		return Cryo.Dictionary.join(props, {
			animationSpeed = Cryo.None,
			children = Cryo.None,
			gradientOffset = Cryo.None,
			isShimmerEnabled = Cryo.None,
			textStyle = shimmerText.textStyle,
		})
	end, { props, shimmerText.textStyle })

	return React.createElement(SduiText, props2, shimmerText.children)
end

return SduiShimmerText