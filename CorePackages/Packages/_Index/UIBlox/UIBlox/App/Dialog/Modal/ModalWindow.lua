local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent
local parent5 = parent4.Parent

local Roact = require(parent5.Roact)
local t = require(parent5.t)
local FitFrame = require(parent5.FitFrame)
local FitFrameVertical = FitFrame.FitFrameVertical

local Images = require(parent3.ImageSet.Images)
local withStyle = require(parent4.Core.Style.withStyle)
local ImageSetComponent = require(parent4.Core.ImageSet.ImageSetComponent)

local getModalWindowWidth = require(parent.getModalWindowWidth)

local rect = Rect.new(8, 8, 9, 9)

local ModalWindow = Roact.PureComponent:extend("ModalWindow")

ModalWindow.validateProps = t.strictInterface({
	isFullHeight = t.boolean,

	screenSize = t.Vector2,
	[Roact.Children] = t.table,

	position = t.optional(t.UDim2),
	anchorPoint = t.optional(t.Vector2),

	distanceFromTop = t.optional(t.number),
})

ModalWindow.defaultProps = { distanceFromTop = 0 }

function ModalWindow:init()
	self.contentSize, self.changeContentSize = Roact.createBinding(Vector2.new(0, 0))
end

function ModalWindow:isFullWidth(x): boolean
	return x < 540
end

function ModalWindow:render()
	return withStyle(function(p)
		local theme = p.Theme
		local screenSize = self.props.screenSize
		local anchorPoint, key, position
		local udim = UDim.new(0, getModalWindowWidth(screenSize.X))
		if self:isFullWidth(screenSize.X) then
			anchorPoint = Vector2.new(0.5, 1)
			key = "component_assets/bullet_17"
			position = self.props.position or UDim2.new(0.5, 0, 1, 0)
		else
			anchorPoint = Vector2.new(0.5, 0.5)
			key = "component_assets/circle_17"
			position = self.props.position or UDim2.new(0.5, 0, 0.5, 0)
		end

		anchorPoint = self.props.anchorPoint or anchorPoint

		if self.props.isFullHeight then
			local udim_2

			if self.props.distanceFromTop > 0 then
				udim_2 = UDim.new(1, -self.props.distanceFromTop)
			else
				udim_2 = UDim.new(1, 0)
				if screenSize.X >= 540 and screenSize.Y >= 700 then
					udim_2 = UDim.new(0.8, 0)
				end
			end
			return Roact.createElement(ImageSetComponent.Button, {
				Position = position,
				Size = UDim2.new(udim, udim_2),
				AnchorPoint = anchorPoint,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Image = Images[key],
				ImageColor3 = theme.BackgroundUIDefault.Color,
				ImageTransparency = theme.BackgroundUIDefault.Transparency,
				ScaleType = Enum.ScaleType.Slice,
				SliceCenter = rect,
				AutoButtonColor = false,
				ClipsDescendants = true,
				Selectable = false,
			}, {
				BackgroundImage = Roact.createElement(ImageSetComponent.Label, {
					Size = UDim2.new(1, 0, 1, 0),
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.new(0.5, 0, 0.5, 0),
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
				}, self.props[Roact.Children]),
			})
		end
		return Roact.createElement(ImageSetComponent.Button, {
			Position = position,
			Size = self.contentSize:map(function(vector)
				return UDim2.new(0, vector.X, 0, vector.Y)
			end),
			AnchorPoint = anchorPoint,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Image = Images[key],
			ImageColor3 = theme.BackgroundUIDefault.Color,
			ImageTransparency = theme.BackgroundUIDefault.Transparency,
			ScaleType = Enum.ScaleType.Slice,
			SliceCenter = rect,
			AutoButtonColor = false,
			ClipsDescendants = true,
			Selectable = false,
		}, {
			BackgroundImage = Roact.createElement(FitFrameVertical, {
				Position = UDim2.new(0.5, 0, 0.5, 0),
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				width = udim,
				[Roact.Change.AbsoluteSize] = function(guiObject)
					self.changeContentSize(guiObject.AbsoluteSize)
				end,
			}, self.props[Roact.Children]),
		})
	end)
end

return ModalWindow