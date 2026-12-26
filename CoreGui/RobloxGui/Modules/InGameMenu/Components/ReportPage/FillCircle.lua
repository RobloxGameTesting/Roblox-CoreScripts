local RunService = game:GetService("RunService")
local CorePackages = game:GetService("CorePackages")

local InGameMenuDependencies = require(CorePackages.Packages.InGameMenuDependencies)
local Roact = InGameMenuDependencies.Roact
local t = InGameMenuDependencies.t
local UIBlox = InGameMenuDependencies.UIBlox

local parent = script.Parent.Parent.Parent

local Assets = require(parent.Resources.Assets)

local ImageSetLabel = UIBlox.Core.ImageSet.ImageSetLabel

local Foundation = require(CorePackages.Packages.Foundation)
local Image = Foundation.Image
local SharedFlags = require(CorePackages.Workspace.Packages.SharedFlags)
local FFlagCoreUiMigrateUIBloxToFoundation = SharedFlags.FFlagCoreUiMigrateUIBloxToFoundation

local color = Color3.fromRGB(98, 98, 99)
local white = Color3.fromRGB(255, 255, 255)
local color2 = Color3.fromRGB(196, 0, 1)

local FillCircle = Roact.PureComponent:extend("FillCircle")

FillCircle.validateProps = t.strictInterface({
	Position = t.UDim2,
	AnchorPoint = t.Vector2,
	fillFraction = t.number,
	largerCircleFraction = t.number,
	popCircleFraction = t.number,
	shakeCircleFraction = t.number,
	BackgroundColor = t.Color3,
})

local function getFillRingZIndex(fillFraction): number -- 1 equivalent call inferred from this helper
	if fillFraction > 0.75 then
		return 8
	elseif fillFraction > 0.5 then
		return 6
	elseif fillFraction > 0.25 then
		return 4
	elseif fillFraction > 0 then
		return 2
	end
	return 0
end

local function linearTween(p, p2, p3) -- 10 equivalent calls inferred from this helper
	local v = (p3 - p2) / 30
	return (p - p2 / 30) / v
end

local function isBetweenFrames(count, p, p2): boolean -- 10 equivalent calls inferred from this helper
	return count >= p / 30 and count <= p2 / 30
end

local function largerCircleAnimation(p, p2, flag, callback)
	if flag then
		p = 4 / 15 - p
	end
	if isBetweenFrames(p, 0, 5) then -- inferred equivalent call
		local linearTween2 = linearTween(p, 0, 5) -- inferred equivalent call
		local v = 16 + 6 * linearTween2
		p2.size(UDim2.new(0, v, 0, v))
	elseif isBetweenFrames(p, 5, 8) then -- inferred equivalent call
		local linearTween2 = linearTween(p, 5, 8) -- inferred equivalent call
		local v = 22 - 2 * linearTween2
		p2.size(UDim2.new(0, v, 0, v))
	elseif p < 0 then
		p2.size(UDim2.new(0, 16, 0, 16))
		callback()
	else
		p2.size(UDim2.new(0, 20, 0, 20))
		callback()
	end
end

local function popCircleAnimation(p, p2, _, callback)
	if isBetweenFrames(p, 0, 3) then -- inferred equivalent call
		local linearTween2 = linearTween(p, 0, 3) -- inferred equivalent call
		local v = 20 + 4 * linearTween2
		p2.size(UDim2.new(0, v, 0, v))
	elseif isBetweenFrames(p, 3, 6) then -- inferred equivalent call
		local linearTween2 = linearTween(p, 3, 6) -- inferred equivalent call
		local v = 24 - 4 * linearTween2
		p2.size(UDim2.new(0, v, 0, v))
	else
		p2.size(UDim2.new(0, 20, 0, 20))
		callback()
	end
end

local function shakeCircleAnimation(p, p2, _, callback)
	if isBetweenFrames(p, 0, 3) then -- inferred equivalent call
		local linearTween2 = linearTween(p, 0, 3) -- inferred equivalent call
		p2.positionOffset(UDim2.new(0, -4 * linearTween2, 0, 0))
	elseif isBetweenFrames(p, 3, 6) then -- inferred equivalent call
		local linearTween2 = linearTween(p, 3, 6) -- inferred equivalent call
		p2.positionOffset(UDim2.new(0, -4 + 12 * linearTween2, 0, 0))
	elseif isBetweenFrames(p, 6, 8) then -- inferred equivalent call
		local linearTween2 = linearTween(p, 6, 8) -- inferred equivalent call
		p2.positionOffset(UDim2.new(0, 8 - 16 * linearTween2, 0, 0))
	elseif isBetweenFrames(p, 8, 10) then -- inferred equivalent call
		local linearTween2 = linearTween(p, 8, 10) -- inferred equivalent call
		p2.positionOffset(UDim2.new(0, -8 + 16 * linearTween2, 0, 0))
	elseif isBetweenFrames(p, 10, 12) then -- inferred equivalent call
		local linearTween2 = linearTween(p, 10, 12) -- inferred equivalent call
		p2.positionOffset(UDim2.new(0, 8 - 16 * linearTween2, 0, 0))
	elseif isBetweenFrames(p, 12, 14) then -- inferred equivalent call
		local linearTween2 = linearTween(p, 12, 14) -- inferred equivalent call
		p2.positionOffset(UDim2.new(0, -8 + 8 * linearTween2, 0, 0))
	else
		p2.positionOffset(UDim2.new(0, 0, 0, 0))
		callback()
	end
end

function FillCircle:init()
	self.sizeBinding, self.sizeBindingUpdate = Roact.createBinding(UDim2.new(0, 16, 0, 16))
	self.largerSizeBinding = self.sizeBinding:map(function(value)
		return value + UDim2.new(0, 2, 0, 2)
	end)
	self.positionOffsetBinding, self.positionOffsetBindingUpdate = Roact.createBinding(UDim2.new(0, 0, 0, 0))

	self.updateBindings = {
		size = self.sizeBindingUpdate,
		positionOffset = self.positionOffsetBindingUpdate,
	}

	self.animationStartTime = nil
	self.animationFunction = nil
	self.reverseAnimation = false
	self.renderSteppedConnection = nil
end

function FillCircle:render()
	local props = self.props

	local color3 = props.fillFraction >= 1 and color2 or white

	return Roact.createElement("Frame", {
		Size = self.sizeBinding,
		Position = props.Position,
		AnchorPoint = props.AnchorPoint,
		BackgroundTransparency = 1,
	}, {
		PositionOffsetFrame = Roact.createElement("Frame", {
			Position = self.positionOffsetBinding,
			Size = UDim2.new(1, 0, 1, 0),
			BorderSizePixel = 0,
			BackgroundColor3 = color,
		}, {
			OuterRing = if FFlagCoreUiMigrateUIBloxToFoundation
				then Roact.createElement(Image, {
					Image = Assets.Images.CircleCutout,
					Size = UDim2.new(1, 0, 1, 0),
					imageStyle = { Color3 = props.BackgroundColor, Transparency = 0 },
					ZIndex = 10,
				})
				else Roact.createElement(ImageSetLabel, {
					Image = Assets.Images.CircleCutout,
					Size = UDim2.new(1, 0, 1, 0),
					ImageColor3 = props.BackgroundColor,
					BackgroundTransparency = 1,
					ZIndex = 10,
				}),

			InnerRing = if FFlagCoreUiMigrateUIBloxToFoundation
				then Roact.createElement(Image, {
					Image = Assets.Images.Circle,
					Size = UDim2.new(1, -4, 1, -4),
					Position = UDim2.new(0.5, 0, 0.5, 0),
					AnchorPoint = Vector2.new(0.5, 0.5),
					imageStyle = { Color3 = props.BackgroundColor, Transparency = 0 },
					ZIndex = 10,
				})
				else Roact.createElement(ImageSetLabel, {
					Image = Assets.Images.Circle,
					Size = UDim2.new(1, -4, 1, -4),
					Position = UDim2.new(0.5, 0, 0.5, 0),
					AnchorPoint = Vector2.new(0.5, 0.5),
					ImageColor3 = props.BackgroundColor,
					BackgroundTransparency = 1,
					ZIndex = 10,
				}),

			FillRingRotationFrame = Roact.createElement("Frame", {
				BackgroundTransparency = 1,
				Size = UDim2.new(0, 0, 0, 0),
				Position = UDim2.new(0.5, 0, 0.5, 0),
				Rotation = props.fillFraction * 360,
				ZIndex = getFillRingZIndex(props.fillFraction), -- inferred equivalent call
			}, {
				FillRing = if FFlagCoreUiMigrateUIBloxToFoundation
					then Roact.createElement(Image, {
						Image = Assets.Images.QuarterCircle,
						Size = self.largerSizeBinding,
						AnchorPoint = Vector2.new(0.5, 0.5),
						imageStyle = { Color3 = color3, Transparency = 0 },
					})
					else Roact.createElement(ImageSetLabel, {
						Image = Assets.Images.QuarterCircle,
						Size = self.largerSizeBinding,
						AnchorPoint = Vector2.new(0.5, 0.5),
						ImageColor3 = color3,
						BackgroundTransparency = 1,
					}),
			}),

			EdgeBlockers = Roact.createElement("Frame", {
				BackgroundTransparency = 1,
				Size = UDim2.new(1, 0, 1, 0),
				ZIndex = 10,
			}, {
				Top = Roact.createElement("Frame", {
					AnchorPoint = Vector2.new(0.5, 1),
					Position = UDim2.new(0.5, 0, 0, 0),
					Size = UDim2.new(1, 4, 0, 2),
					BackgroundColor3 = props.BackgroundColor,
					BorderSizePixel = 0,
				}),

				Right = Roact.createElement("Frame", {
					AnchorPoint = Vector2.new(0, 0.5),
					Position = UDim2.new(1, 0, 0.5, 0),
					Size = UDim2.new(0, 2, 1, 4),
					BackgroundColor3 = props.BackgroundColor,
					BorderSizePixel = 0,
				}),

				Bottom = Roact.createElement("Frame", {
					AnchorPoint = Vector2.new(0.5, 0),
					Position = UDim2.new(0.5, 0, 1, 0),
					Size = UDim2.new(1, 4, 0, 2),
					BackgroundColor3 = props.BackgroundColor,
					BorderSizePixel = 0,
				}),

				Left = Roact.createElement("Frame", {
					AnchorPoint = Vector2.new(1, 0.5),
					Position = UDim2.new(0, 0, 0.5, 0),
					Size = UDim2.new(0, 2, 1, 4),
					BackgroundColor3 = props.BackgroundColor,
					BorderSizePixel = 0,
				}),
			}),

			TopLeftFill = Roact.createElement("Frame", {
				Size = UDim2.new(0.5, 0, 0.5, 0),
				BackgroundColor3 = props.fillFraction >= 1 and color3 or color,
				BorderSizePixel = 0,
				ZIndex = if props.fillFraction >= 1 then 9 else 7,
			}),

			BottomLeftFill = Roact.createElement("Frame", {
				Size = UDim2.new(0.5, 0, 0.5, 0),
				Position = UDim2.new(0, 0, 0.5, 0),
				BackgroundColor3 = props.fillFraction >= 0.75 and color3 or color,
				BorderSizePixel = 0,
				ZIndex = if props.fillFraction >= 0.75 then 9 else 5,
			}),

			BottomRightFill = Roact.createElement("Frame", {
				Size = UDim2.new(0.5, 0, 0.5, 0),
				Position = UDim2.new(0.5, 0, 0.5, 0),
				BackgroundColor3 = props.fillFraction >= 0.5 and color3 or color,
				BorderSizePixel = 0,
				ZIndex = if props.fillFraction >= 0.5 then 9 else 3,
			}),

			TopRightFill = Roact.createElement("Frame", {
				Size = UDim2.new(0.5, 0, 0.5, 0),
				Position = UDim2.new(0.5, 0, 0, 0),
				BackgroundColor3 = props.fillFraction >= 0.25 and color3 or color,
				BorderSizePixel = 0,
				ZIndex = if props.fillFraction >= 0.25 then 9 else 1,
			}),
		}),
	})
end

function FillCircle:didUpdate(data, _)
	local flag = data.fillFraction >= data.largerCircleFraction
	local flag2 = self.props.fillFraction >= self.props.largerCircleFraction
	if flag ~= flag2 then
		self:playAnimation(largerCircleAnimation, not flag2)
	end

	local flag3 = data.fillFraction >= data.popCircleFraction
	if self.props.fillFraction >= self.props.popCircleFraction and not flag3 then
		self:playAnimation(popCircleAnimation, false)
	end

	local flag4 = data.fillFraction >= data.shakeCircleFraction
	if self.props.fillFraction >= self.props.shakeCircleFraction and not flag4 then
		self:playAnimation(shakeCircleAnimation, false)
	end
end

function FillCircle:playAnimation(animationFunction, reverseAnimation)
	if self.animationFunction then
		self.animationFunction(100, self.updateBindings, self.reverseAnimation, function() end)
	end
	self.animationStartTime = tick()
	self.animationFunction = animationFunction
	self.reverseAnimation = reverseAnimation
	if not self.renderSteppedConnection then
		self.renderSteppedConnection = RunService.RenderStepped:Connect(function()
			self.animationFunction(
				tick() - self.animationStartTime,
				self.updateBindings,
				self.reverseAnimation,
				function()
					self:stopAnimation()
				end
			)
		end)
	end
end

function FillCircle:stopAnimation()
	if self.renderSteppedConnection then
		self.renderSteppedConnection:Disconnect()
		self.renderSteppedConnection = nil
	end
end

function FillCircle:willUnmount()
	self:stopAnimation()
end

return FillCircle