local AvatarExperienceUIKit = script:FindFirstAncestor("AvatarExperienceUIKit")
local parent = AvatarExperienceUIKit.Parent
local React = require(parent.React)
local ReactOtter = require(parent.ReactOtter)
local Foundation = require(parent.Foundation)
local makeOtterSpringValue = require(AvatarExperienceUIKit.Utils.makeOtterSpringValue)

local View = Foundation.View

local options = {
	dampingRatio = 1,
	frequency = 3.5,
}

local function toFullWidthSize(yOffset: number): UDim2
	return UDim2.new(1, 0, 0, yOffset)
end

local function DescriptionCollapseFrame(props)
	local animatedBinding, fn = ReactOtter.useAnimatedBinding(props.height)
	local ref = React.useRef(props.isExpanded)

	React.useEffect(function()
		if ref.current ~= props.isExpanded then
			ref.current = props.isExpanded
			fn(makeOtterSpringValue(props.height, options))
		else
			fn((ReactOtter.instant(props.height)))
		end
	end, { props.height, props.isExpanded })

	local size = React.useMemo(function()
		return animatedBinding:map(toFullWidthSize)
	end, { animatedBinding })

	return React.createElement(View, {
		tag = "clip",
		Size = size,
		LayoutOrder = props.LayoutOrder,
		testId = props.testId,
	}, props.children)
end

return DescriptionCollapseFrame