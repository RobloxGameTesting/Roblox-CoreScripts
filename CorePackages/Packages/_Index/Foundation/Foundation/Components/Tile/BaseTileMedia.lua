local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)

local BaseTileMediaClipping = require(Foundation.Enums.BaseTileMediaClipping)
local TileAspectRatio = require(Foundation.Enums.TileAspectRatio)
local Types = require(Foundation.Components.Types)
local getBaseTileMediaCorners = require(script.Parent.getBaseTileMediaCorners)
local getTestIdTag = require(Foundation.Utility.getTestIdTag)
local mapBindable = require(Foundation.Utility.mapBindable)
local useTokens = require(Foundation.Providers.Style.useTokens)

local aspectRatios = {
	[TileAspectRatio.Ratio1x1] = 1,
	[TileAspectRatio.Ratio16x9] = 16 / 9,
	[TileAspectRatio.Ratio2x3] = 2 / 3,
}

local udim = UDim2.fromScale(1, 1)

local function BaseTileMedia(props)
	local tokens = useTokens()

	local aspectRatio = aspectRatios[props.aspectRatio]
	local tileSize = if typeof(props.tileSize) == "UDim2" then props.tileSize else nil
	local offset
	if tileSize ~= nil and tileSize.X.Scale == 0 and not props.isSizeConstrained then
		offset = tileSize.X.Offset
	end

	local udim_2 = if offset ~= nil then UDim2.fromOffset(offset, offset / aspectRatio) else udim
	local size = if props.maxHeight ~= nil
		then props.maxHeight:map(function(yOffset: number?)
			return if yOffset ~= nil then UDim2.new(1, 0, 0, yOffset) else udim_2
		end)
		else udim_2

	local baseTileMediaCorners = getBaseTileMediaCorners(tokens, props.isContained)

	return React.createElement(
		props.clippingStyle == BaseTileMediaClipping.Rounded and props.content ~= nil and "CanvasGroup" or "Frame",
		{
			BackgroundColor3 = mapBindable(props.backgroundStyle, function(p)
				return p.Color3
			end),
			BackgroundTransparency = mapBindable(props.backgroundStyle, function(p)
				return p.Transparency
			end),
			BorderSizePixel = 0,
			ClipsDescendants = props.clippingStyle ~= BaseTileMediaClipping.None,
			LayoutOrder = props.LayoutOrder,
			Size = size,
			[React.Tag] = getTestIdTag(props.testId),
		},
		{
			Corner = React.createElement("UICorner", {
				TopLeftRadius = baseTileMediaCorners.TopLeftRadius,
				TopRightRadius = baseTileMediaCorners.TopRightRadius,
				BottomLeftRadius = baseTileMediaCorners.BottomLeftRadius,
				BottomRightRadius = baseTileMediaCorners.BottomRightRadius,
				[React.Tag] = getTestIdTag(`{props.testId}--corner`),
			}),
			AspectRatio = if offset == nil or props.maxHeight ~= nil
				then React.createElement("UIAspectRatioConstraint", {
					AspectRatio = aspectRatio,
					AspectType = Enum.AspectType.FitWithinMaxSize,
					DominantAxis = Enum.DominantAxis.Width,
				})
				else nil,

			Content = props.content,
		}
	)
end

return React.memo(BaseTileMedia)