local Squads = script:FindFirstAncestor("Squads")
local parent = Squads.Parent

local Cryo = require(parent.Cryo)

local dependencies = require(Squads.dependencies)

local Foundation = dependencies.Foundation
local React = dependencies.React

local useTokens = Foundation.Hooks.useTokens
local Image = Foundation.Image
local View = Foundation.View

function HorizontalFacepileGroup(p)
	local tokens = useTokens()

	local v = {
		avatarSize = 0,
		images = {},
		layoutOrder = 1,
		imageBackgroundStyle = nil,
		imageBorderStyle = {
			Color = tokens.Color.Extended.Green.Green_800.Color3,
			Transparency = tokens.Color.Extended.Green.Green_800.Transparency,
		},
	}

	local union = Cryo.Dictionary.union(v, p)

	local xOffset = React.useMemo(function()
		local len = #union.images
		if len <= 0 then
			return 0
		end

		local avatarSize = union.avatarSize
		for _ = 2, len do
			avatarSize += union.avatarSize - 4
		end

		return avatarSize
	end, { #union.images, union.avatarSize })

	local children = React.useMemo(function()
		local len = #union.images
		local children = {}
		for i, image in ipairs(union.images) do
			local v = if i == 1 then 0 else 4

			table.insert(
				children,
				React.createElement(Image, {
					Image = image,
					backgroundStyle = if union.imageBackgroundStyle then union.imageBackgroundStyle else nil,
					Size = UDim2.fromOffset(union.avatarSize, union.avatarSize),
					Position = UDim2.new(0, union.avatarSize * (i - 1) - v * (i - 1), 0.5, 0),
					tag = "anchor-center-left bg-surface-100 radius-circle",
					ZIndex = len - i + 1,
					testId = if union.testId then `{union.testId}--image-{i}` else nil,
				}, {
					UIStroke = React.createElement("UIStroke", {
						Color = if union.imageBorderStyle
							then union.imageBorderStyle.Color
							else tokens.Color.Extended.Green.Green_800.Color3,
						Transparency = if union.imageBorderStyle
							then union.imageBorderStyle.Transparency
							else tokens.Color.Extended.Green.Green_800.Transparency,
						Thickness = tokens.Stroke.Thick,
					}),
				})
			)
		end

		return children
	end, { union.avatarSize, union.images, union.imageBackgroundStyle, union.imageBorderStyle, union.testId })

	return React.createElement(View, {
		Size = UDim2.fromOffset(xOffset, union.avatarSize),
		BackgroundTransparency = 1,
		LayoutOrder = if union.layoutOrder then union.layoutOrder else nil,
		testId = union.testId,
	}, { children })
end

return HorizontalFacepileGroup