local AvatarWorkshop = script:FindFirstAncestor("AvatarWorkshop")
local parent = AvatarWorkshop.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local useTokens = Foundation.Hooks.useTokens

local white = Color3.new(1, 1, 1)

local function deduplicateColors(skinColors)
	local skinColors2 = {}
	local set = {}

	for _, skinColor in skinColors do
		local text = tostring(skinColor)
		if not set[text] then
			table.insert(skinColors2, skinColor)
			set[text] = true
		end
	end

	return skinColors2
end

local function generateColorSequence(colors): ColorSequence
	local len = #colors
	local v = len - 1 + 1.6
	local v2 = 1 / v

	local colorSequenceKeypoints = {}

	for i, color in colors do
		local time = if i == 1 then 0 elseif i == len then 1 else (i - 1 + 0.8) * v2

		table.insert(colorSequenceKeypoints, ColorSequenceKeypoint.new(time, color))
	end

	return ColorSequence.new(colorSequenceKeypoints)
end

local function SkinColorSlot(props)
	local tokens = useTokens()

	local list = React.useMemo(function()
		return deduplicateColors(props.skinColors)
	end, { props.skinColors })

	local color = React.useMemo(function()
		return if #list > 1 then generateColorSequence(list) else nil
	end, { list })

	if #list == 0 then
		return nil
	end

	return React.createElement(Foundation.View, {
		tag = "position-center-center anchor-center-center radius-circle",
		Size = UDim2.fromScale(0.4, 0.4),
		backgroundStyle = {
			Color3 = if color then white else list[1],
			Transparency = 0,
		},
		stroke = {
			Color = tokens.Color.System.Contrast.Color3,
			Thickness = 2,
		},
	}, {
		Gradient = if color
			then React.createElement("UIGradient", {
				Rotation = 45,
				Color = color,
			})
			else nil,
	})
end

return SkinColorSlot