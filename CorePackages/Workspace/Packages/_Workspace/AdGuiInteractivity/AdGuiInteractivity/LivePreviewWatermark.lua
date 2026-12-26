local parent = script.Parent
local parent2 = parent.Parent
local Roact = require(parent2.Roact)

local Flags = require(script.Parent.Flags)
local fStringAdGuiLivePreviewWatermark = Flags.GetFStringAdGuiLivePreviewWatermark()
local fStringAdGuiLivePreviewWatermarkV2 = Flags.GetFStringAdGuiLivePreviewWatermarkV2()
local fStringLivePreviewPlaceId = Flags.GetFStringLivePreviewPlaceId()
local fFlagUseV2LivePreviewWatermark = Flags.GetFFlagUseV2LivePreviewWatermark()

local LivePreviewWatermark = Roact.PureComponent:extend("LivePreviewWatermark")

function LivePreviewWatermark:init()
	self.placeId = tostring(game.PlaceId)
end

function LivePreviewWatermark:render()
	local isVisible = fStringLivePreviewPlaceId == self.placeId and self.props.IsVisible

	return isVisible and Roact.createElement("ImageLabel", {
		Image = fFlagUseV2LivePreviewWatermark and fStringAdGuiLivePreviewWatermarkV2
			or fStringAdGuiLivePreviewWatermark,
		Size = fFlagUseV2LivePreviewWatermark and UDim2.new(1, 0, 1, 0) or UDim2.new(0.5, 0, 0.5, 0),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, 0),
		ScaleType = Enum.ScaleType.Fit,
		ZIndex = -999,
		Transparency = 1,
		ImageTransparency = if fFlagUseV2LivePreviewWatermark then 0 else 0.7,
		Rotation = if fFlagUseV2LivePreviewWatermark then 0 else 15,
	}) or nil
end

return LivePreviewWatermark