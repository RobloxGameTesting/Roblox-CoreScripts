local parent = script.Parent.Parent.Parent
local parent2 = parent.Parent
local React = require(parent2.React)
local Foundation = require(parent2.Foundation)

local function TouchControlIcon(props)
	local tokens = Foundation.Hooks.useTokens()
	local diameter = if props.iconDiameter then props.diameter else tokens.Size.Size_600
	local scale = if props.diameter ~= diameter then props.diameter / diameter else nil
	local iconDiameter = props.iconDiameter or tokens.Size.Size_400
	local alignxcenteralignycenterradiuscircle = props.showBackground ~= false and props.assetId == nil
	local style
	if not alignxcenteralignycenterradiuscircle or props.inverted then
		style = tokens.Color.Content.Emphasis
	else
		style = tokens.Color.Surface.Surface_100
	end
	local v = if props.inverted then tokens.Color.Surface.Surface_100 else tokens.Color.Content.Muted
	local v2 = if props.disabled then 0.5 else 1

	return React.createElement(Foundation.View, {
		Size = UDim2.fromOffset(diameter, diameter),

		scale = scale,
		Position = props.Position,
		AnchorPoint = props.AnchorPoint,
		LayoutOrder = props.LayoutOrder,
		tag = {
			["align-x-center align-y-center radius-circle"] = alignxcenteralignycenterradiuscircle,
			["align-x-center align-y-center"] = not alignxcenteralignycenterradiuscircle,
		},
		backgroundStyle = if alignxcenteralignycenterradiuscircle
			then { Color3 = v.Color3, Transparency = 1 - (1 - v.Transparency) * v2 }
			else tokens.Color.None,
		testId = props.testId .. "Container",
	}, {
		Icon = if props.assetId ~= nil
			then React.createElement("ImageLabel", {
				Size = UDim2.fromScale(1, 1),
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				BackgroundTransparency = 1,
				Image = props.assetId,
				ImageTransparency = 1 - v2,
				ScaleType = Enum.ScaleType.Fit,
				[React.Tag] = "data-testid=" .. props.testId,
			})
			else React.createElement(Foundation.Icon, {
				name = props.name,
				variant = Foundation.Enums.IconVariant.Filled,
				size = iconDiameter,
				style = style,
				testId = props.testId,
			}),
	})
end

return React.memo(TouchControlIcon)