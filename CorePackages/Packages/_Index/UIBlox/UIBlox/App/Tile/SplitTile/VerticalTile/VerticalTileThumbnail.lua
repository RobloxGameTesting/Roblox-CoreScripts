local parent = script.Parent.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent
local parent5 = parent4.Parent

local React = require(parent5.React)

local LoadableImage = require(parent3.Loading.LoadableImage)
local StyleTypes = require(parent3.Style.StyleTypes)

local udim = UDim.new(0, 8)

local function VerticalTileThumbnail(props)
	local aspectRatio = props.aspectRatio
	local isTopRounded = props.isTopRounded
	local isBottomRounded = props.isBottomRounded
	local thumbnail = props.thumbnail
	local border = props.border

	local v = isTopRounded and isBottomRounded
	local v2 = not v and (isTopRounded or isBottomRounded)
	local v3 = if border ~= nil then border.CornerRadius else udim

	return React.createElement("Frame", {
		Size = if aspectRatio then UDim2.new(1, 0, aspectRatio, 0) else UDim2.new(1, 0, 1, 0),
		SizeConstraint = if aspectRatio then Enum.SizeConstraint.RelativeXX else nil,
		BackgroundTransparency = 1,
	}, {
		TopFrame = React.createElement("Frame", {
			Position = UDim2.fromScale(0, 0),
			Size = UDim2.fromScale(1, if not v2 then 1 else 0.5),
			ClipsDescendants = true,
			BackgroundTransparency = 1,
		}, {
			TopImage = React.createElement(LoadableImage, {
				BackgroundTransparency = 1,
				Image = thumbnail,
				Position = UDim2.fromScale(0, 0),
				Size = UDim2.fromScale(1, if not v2 then 1 else 2),
				cornerRadius = if v or isTopRounded then v3 else nil,
				showFailedStateWhenLoadingFailed = true,
				useShimmerAnimationWhileLoading = true,
			}),
		}),
		BottomFrame = if v2
			then React.createElement("Frame", {
				Position = UDim2.fromScale(0, 0.5),
				Size = UDim2.fromScale(1, 0.5),
				ClipsDescendants = true,
				BackgroundTransparency = 1,
			}, {
				BottomImage = React.createElement(LoadableImage, {
					BackgroundTransparency = 1,
					Image = thumbnail,
					Position = UDim2.fromScale(0, -1),
					Size = UDim2.fromScale(1, 2),
					cornerRadius = if v or isBottomRounded then v3 else nil,
					showFailedStateWhenLoadingFailed = true,
					useShimmerAnimationWhileLoading = true,
				}),
			})
			else nil,
	})
end

return VerticalTileThumbnail