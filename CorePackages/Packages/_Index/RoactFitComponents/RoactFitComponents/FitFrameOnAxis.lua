-- 12 of 12 functions are the same as in RoactFitComponents 2.1.1 (Roblox, MIT) and take their names from there

local root = script.Parent
local Packages = root.Parent

local Cryo = require(Packages.Cryo)
local Roact = require(Packages.Roact)
local isRoact17 = require(root.isRoact17)

local Rect = require(root.Rect)

local Axis = {
	Horizontal = {},
	Vertical = {},
	Both = {},
}

local FitFrameOnAxis = Roact.PureComponent:extend("FitFrameOnAxis")

FitFrameOnAxis.defaultProps = {
	axis = Axis.Vertical,
	minimumSize = UDim2.new(UDim.new(0, 0), UDim.new(0, 0)),
	margin = Rect.square(0),

	FillDirection = Enum.FillDirection.Vertical,
	HorizontalAlignment = Enum.HorizontalAlignment.Left,
	ImageSet = {},
	VerticalAlignment = Enum.VerticalAlignment.Top,
	contentPadding = UDim.new(0, 0),
	textProps = nil,
}

function FitFrameOnAxis:init()
	self.layoutRef = Roact.createRef()
	if isRoact17() then
		self.frameRef = self.props.forwardedRef or Roact.createRef()
	else
		self.frameRef = self.props[Roact.Ref] or Roact.createRef()
	end

	function self.onResize()
		local currentLayout = self.layoutRef.current
		local currentFrame = self.frameRef.current
		if not currentFrame or not currentLayout then
			return
		end

		currentFrame.Size = self:__getSize(currentLayout)
	end
end

function FitFrameOnAxis:render()
	assert(self.props.Size == nil, "Size is not a valid property of FitFrameOnAxis. Did you mean `minimumSize`?")
	local children = self.props[Roact.Children] or {}
	local filteredProps = self:__getFilteredProps()

	local instanceType = self.props.onActivated and "ImageButton" or "ImageLabel"

	local children = Cryo.Dictionary.join(children, {
		["$layout"] = Roact.createElement("UIListLayout", {
			FillDirection = self.props.FillDirection,
			HorizontalAlignment = self.props.HorizontalAlignment,
			Padding = self.props.contentPadding,
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = self.props.VerticalAlignment,

			[Roact.Change.AbsoluteContentSize] = self.onResize,
			[Roact.Ref] = self.layoutRef,
		}),
		["$margin"] = Roact.createElement("UIPadding", {
			PaddingLeft = UDim.new(0, self.props.margin.left),
			PaddingRight = UDim.new(0, self.props.margin.right),
			PaddingTop = UDim.new(0, self.props.margin.top),
			PaddingBottom = UDim.new(0, self.props.margin.bottom),
		}),
	})

	if self.props.textProps then
		return Roact.createElement(instanceType, filteredProps, {
			TextLabel = Roact.createElement("TextLabel", Cryo.Dictionary.join(self.props.textProps, {
				BackgroundTransparency = 1,
				Size = UDim2.fromScale(1, 1),
			})),

			ChildFrame = Roact.createElement("Frame", {
				BackgroundTransparency = 1,
				Size = UDim2.fromScale(1, 1),
			}, children),
		})
	end
	return Roact.createElement(instanceType, filteredProps, children)
end

function FitFrameOnAxis:didMount()
	self.onResize()
end

function FitFrameOnAxis:didUpdate()
	self.onResize()
end

function FitFrameOnAxis:__getFilteredProps()
	local filteredProps = Cryo.Dictionary.join(self.props.ImageSet, {
		[Roact.Ref] = self.frameRef,
		[Roact.Event.Activated] = self.props.onActivated,
	})

	for property, _ in pairs(FitFrameOnAxis.defaultProps) do
		filteredProps[property] = Cryo.None
	end

	filteredProps.textProps = Cryo.None

	return Cryo.Dictionary.join(self.props, filteredProps, {
		onActivated = Cryo.None,
		forwardedRef = Cryo.None,
		[Roact.Children] = Cryo.None,
	})
end

function FitFrameOnAxis:__getSize(currentLayout)
	if self.props.axis == Axis.Both then
		return self:__getBothAxisSize(currentLayout)
	end

	local axisUDim = self:__getAxisUDim(currentLayout.AbsoluteContentSize)
	local otherUDim = self:__getOtherUDim()

	if self.props.axis == Axis.Vertical then
		return UDim2.new(otherUDim, axisUDim)
	elseif self.props.axis == Axis.Horizontal then
		return UDim2.new(axisUDim, otherUDim)
	end
end

function FitFrameOnAxis:__getBothAxisSize(currentLayout): UDim2
	local minimumSize = self.props.minimumSize
	local absoluteContentSize = currentLayout.AbsoluteContentSize

	local xAxis = UDim.new(minimumSize.X.Scale, absoluteContentSize.X + self:__getHorizontalMargin())
	local yAxis = UDim.new(minimumSize.Y.Scale, absoluteContentSize.Y + self:__getVerticalMargin())

	return UDim2.new(xAxis, yAxis)
end

function FitFrameOnAxis:__getAxisUDim(vector2): UDim
	local minimumSize = self.props.minimumSize

	local targetUDim
	local lengthOfChildren
	if self.props.axis == Axis.Vertical then
		targetUDim = minimumSize.Y
		lengthOfChildren = vector2.Y + self:__getVerticalMargin()
	elseif self.props.axis == Axis.Horizontal then
		targetUDim = minimumSize.X
		lengthOfChildren = vector2.X + self:__getHorizontalMargin()
	end

	return UDim.new(targetUDim.Scale, math.max(lengthOfChildren, targetUDim.Offset))
end

function FitFrameOnAxis:__getVerticalMargin()
	return self.props.margin.top + self.props.margin.bottom
end

function FitFrameOnAxis:__getHorizontalMargin()
	return self.props.margin.left + self.props.margin.right
end

function FitFrameOnAxis:__getOtherUDim()
	local minimumSize = self.props.minimumSize

	if self.props.axis == Axis.Vertical then
		return minimumSize.X
	elseif self.props.axis == Axis.Horizontal then
		return minimumSize.Y
	end
end

local FitFrameOnAxisForwardRef = if isRoact17()
	then Roact.forwardRef(function(props, ref)
		return Roact.createElement(FitFrameOnAxis, Cryo.Dictionary.join(props, {
			forwardedRef = ref,
		}))
	end)
	else FitFrameOnAxis

FitFrameOnAxisForwardRef.Axis = Axis

return FitFrameOnAxisForwardRef