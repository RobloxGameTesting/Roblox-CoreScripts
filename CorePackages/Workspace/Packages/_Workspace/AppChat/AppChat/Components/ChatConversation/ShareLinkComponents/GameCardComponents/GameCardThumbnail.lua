local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local React = require(parent.React)
local Cryo = require(parent.Cryo)

local Foundation = require(parent.Foundation)
local Image = Foundation.Image
local useTokens = Foundation.Hooks.useTokens

local RoundedVariant = require(AppChat.Enums.RoundedVariant)
local getGameCardThumbnailCornerRadii = require(script.Parent.getGameCardThumbnailCornerRadii)

local FFlagAppChatNativeFoundationCornerRadii = require(AppChat.Flags.FFlagAppChatNativeFoundationCornerRadii)

local v = {
	LayoutOrder = 0,
	aspectRatio = 1,
	Visible = true,
}

local numberSequenceKeypoints = {
	NumberSequenceKeypoint.new(0, 1),
	NumberSequenceKeypoint.new(0.1, 1),
	NumberSequenceKeypoint.new(0.4, 0),
	NumberSequenceKeypoint.new(1, 0),
}

local function GameCardThumbnail(p)
	local union = Cryo.Dictionary.union(v, p)
	local tokens = useTokens()

	local size_500 = tokens.Size.Size_500

	if FFlagAppChatNativeFoundationCornerRadii then
		return React.createElement(Image, {
			Size = UDim2.new(1, 0, 1, 0),
			Image = union.gameThumbnail,
			ZIndex = 0,
			LayoutOrder = union.LayoutOrder,
			aspectRatio = {
				AspectRatio = union.aspectRatio,
				AspectType = Enum.AspectType.ScaleWithParentSize,
				DominantAxis = Enum.DominantAxis.Width,
			},
			cornerRadius = getGameCardThumbnailCornerRadii(union.roundedVariant, size_500),
			onActivated = union.onActivated,
			Visible = union.Visible,
		})
	end

	local result = React.useMemo(function()
		local v = math.deg(math.atan(union.aspectRatio))

		return {
			[RoundedVariant.Top] = 90,
			[RoundedVariant.TopLeft] = v + 0,
			[RoundedVariant.TopRight] = 180 - v,
		}
	end, { union.aspectRatio })

	local transparencyGradient = React.useMemo(function()
		return React.createElement("UIGradient", {
			Rotation = if union.roundedVariant then result[union.roundedVariant] else 0,
			Transparency = NumberSequence.new(numberSequenceKeypoints),
		})
	end, { union.roundedVariant, result })

	return React.createElement(Image, {
		Size = UDim2.new(1, 0, 1, 0),
		Image = union.gameThumbnail,
		ZIndex = 0,
		LayoutOrder = union.LayoutOrder,
		aspectRatio = {
			AspectRatio = union.aspectRatio,
			AspectType = Enum.AspectType.ScaleWithParentSize,
			DominantAxis = Enum.DominantAxis.Width,
		},
		cornerRadius = UDim.new(0, size_500),
		onActivated = union.onActivated,
		Visible = union.Visible,
	}, {
		OverlayImage = React.createElement(Image, {
			tag = "size-full",
			Image = union.gameThumbnail,
			Visible = union.Visible,
		}, { TransparencyGradient = transparencyGradient }),
	})
end

return React.memo(GameCardThumbnail)