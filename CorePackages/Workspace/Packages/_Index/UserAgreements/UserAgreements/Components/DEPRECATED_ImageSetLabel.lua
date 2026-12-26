local parent = script.Parent.Parent
local dependencies = require(parent.dependencies)

local GuiService = game:GetService("GuiService")
local Roact = dependencies.Roact
local AppCommonLib = dependencies.AppCommonLib
local RobloxAppAssets = dependencies.RobloxAppAssets
local Cryo = dependencies.Cryo

local Immutable = AppCommonLib.Immutable
local GetImageSetData = RobloxAppAssets.GetImageSetData
local GetImageSetPathPattern = RobloxAppAssets.GetImageSetPathPattern

local ImageSetLabel = Roact.PureComponent:extend("ImageSetLabel")

function ImageSetLabel:render()
	local imageSetData, v = GetImageSetData(GuiService:GetResolutionScale())
	local entry = imageSetData[self.props.Image]

	if not entry then
		local forwardRef = self.props.forwardRef
		local props = Immutable.RemoveFromDictionary(self.props, "forwardRef")
		props[Roact.Ref] = forwardRef
		return Roact.createElement("ImageLabel", props)
	end

	local forwardRef = self.props.forwardRef
	local props = Immutable.RemoveFromDictionary(
		self.props,
		"Image",
		"ImageRectOffset",
		"ImageRectSize",
		"SliceCenter",
		"forwardRef"
	)
	props[Roact.Ref] = forwardRef

	if self.props.Image then
		props.Image = GetImageSetPathPattern(entry.ImageSet)
	end

	if self.props.ImageRectOffset then
		props.ImageRectOffset = Vector2.new(
			entry.ImageRectOffset.X + self.props.ImageRectOffset.X * v,
			entry.ImageRectOffset.Y + self.props.ImageRectOffset.Y * v
		)
	else
		props.ImageRectOffset = entry.ImageRectOffset
	end

	if self.props.ImageRectSize then
		props.ImageRectSize = Vector2.new(self.props.ImageRectSize.X * v, self.props.ImageRectSize.Y * v)
	else
		props.ImageRectSize = entry.ImageRectSize
	end

	if self.props.SliceCenter then
		props.SliceCenter = Rect.new(
			self.props.SliceCenter.Min.X * v,
			self.props.SliceCenter.Min.Y * v,
			self.props.SliceCenter.Max.X * v,
			self.props.SliceCenter.Max.Y * v
		)
		if self.props.SliceScale then
			props.SliceScale = self.props.SliceScale / v
		else
			props.SliceScale = 1 / v
		end
	end

	return Roact.createElement("ImageLabel", props)
end

return Roact.forwardRef(function(p, forwardRef)
	return Roact.createElement(
		ImageSetLabel,
		Cryo.Dictionary.join(p, { forwardRef = forwardRef })
	)
end)