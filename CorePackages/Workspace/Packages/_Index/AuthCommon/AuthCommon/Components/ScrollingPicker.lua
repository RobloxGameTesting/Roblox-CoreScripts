local AuthCommon = script:FindFirstAncestor("AuthCommon")
local parent = AuthCommon.Parent
local Roact = require(parent.Roact)
local React = require(parent.React)

local Cryo = require(parent.Cryo)
local UIBlox = require(parent.UIBlox)
local withStyle = UIBlox.Style.withStyle

local ScrollingPickerDirection = require(AuthCommon.Enums.ScrollingPickerDirection)

local Otter = require(parent.Otter)

local FitChildren = require(AuthCommon.Components.FitChildren)
local FFlagScrollingPickerWheelFixes = require(AuthCommon.Flags.FFlagScrollingPickerWheelFixes)

local scrollingAxises = {
	[ScrollingPickerDirection.Horizontal] = "X",
	[ScrollingPickerDirection.Vertical] = "Y",
}

local subAxises = {
	[ScrollingPickerDirection.Horizontal] = "Y",
	[ScrollingPickerDirection.Vertical] = "X",
}

local duration = game:DefineFastInt("ScrollingPickerSlowScrollStepWaitMs", 100)

local defineFastInt = game:DefineFastInt("ScrollingPickerMaximumPickerChangePerInput", 1)
local exponent = game:DefineFastInt("ScrollingPickerSmallInputDecayFactor", 3)

local _ = {
	spring = "spring",
	instant = "instant",
}

local ScrollingPicker = Roact.PureComponent:extend("ScrollingPicker")

ScrollingPicker.MOUSE_WHEEL_STEP_THRESHOLD = 0.1

ScrollingPicker.defaultProps = {
	layoutOrder = 0,
	parentSpecifiedTarget = 1,
	entries = {},
	entrySizeOnScrollingAxis = 10,
	scrollDirection = ScrollingPickerDirection.Vertical,
	clipsDescendants = true,
	shouldExpandTapTarget = false,
	tapTargetExpansionSize = 0,
	minTargetIndex = 1,
}

local object = setmetatable({
	[Enum.UserInputType.MouseButton1] = true,
	[Enum.UserInputType.Touch] = true,
}, {
	__index = function(self, _): boolean
		return false
	end,
})

function ScrollingPicker:init()
	local props = self.props
	local parentSpecifiedTarget = props.parentSpecifiedTarget
	local scrollDirection = props.scrollDirection
	local shouldExpandTapTarget = props.shouldExpandTapTarget

	self.state = {
		scrollDirection = scrollDirection,
		scrollingAxis = scrollingAxises[scrollDirection],
		subAxis = subAxises[scrollDirection],
	}

	self.isMounted = false

	self.currentIndex = 1
	self.targetEntryRef = Roact.createRef()
	self.targetIndex = parentSpecifiedTarget
	self.isEntrySelected = false

	self.isTargetIndexSetByUserInput = false
	self.timeInputBegan = tick()

	self.recognizedInputBegan = false
	self.inputChanged = false
	self.inputPositionAtInputBegan = 0
	self.inputPreviousPositionScrollingAxis = 0
	self.scrollRef = Roact.createRef()
	self.shouldExpandTapTarget = shouldExpandTapTarget
	self.tapTargetExpansionSize = props.tapTargetExpansionSize

	self.scrollDeltaAccumulator = 0

	function self.getCenterIndexByPosition(x: number): number
		local props = self.props
		local entrySizeOnScrollingAxis = props.entrySizeOnScrollingAxis

		return math.floor(-x / entrySizeOnScrollingAxis) + 1
	end

	function self.getCenterIndexByScrollPosition(p: number)
		local props = self.props
		local entrySizeOnScrollingAxis = props.entrySizeOnScrollingAxis

		p -= entrySizeOnScrollingAxis / 2
		return self.getCenterIndexByPosition(p)
	end

	function self.updateParent()
		local props = self.props
		local onCurrentIndexChanged = props.onCurrentIndexChanged
		local onSelectedIndexChanged = props.onSelectedIndexChanged

		if onCurrentIndexChanged then
			onCurrentIndexChanged(self.currentIndex)
		end

		if onSelectedIndexChanged and self.currentIndex == self.targetIndex then
			onSelectedIndexChanged(self.currentIndex, self.isTargetIndexSetByUserInput)
		end
	end

	function self.onScrollPositionChanged()
		if self.scrollRef.current then
			local scrollingAxis = self.state.scrollingAxis
			local offset = self.scrollRef.current.Position[scrollingAxis].Offset
			local centerIndex = self.getCenterIndexByScrollPosition(offset)
			if centerIndex ~= self.currentIndex then
				self.currentIndex = centerIndex
				self.updateParent()
			end
		end
	end

	function self.updateTargetIndex(data)
		local props = self.props
		local newTargetIndex = data.newTargetIndex
		local isSetByUserInput = data.isSetByUserInput
		local otterAnimationType = data.otterAnimationType

		if otterAnimationType == nil then
			otterAnimationType = "spring"
		end

		local entries = props.entries
		local entrySizeOnScrollingAxis = props.entrySizeOnScrollingAxis

		local targetIndex
		if #entries < 1 then
			targetIndex = 0
		else
			targetIndex = math.clamp(newTargetIndex, math.max(1, props.minTargetIndex or 1), #entries)
		end

		self.targetIndex = targetIndex
		self.isTargetIndexSetByUserInput = isSetByUserInput

		self.motor:setGoal(Otter[otterAnimationType](-(entrySizeOnScrollingAxis * (self.targetIndex - 1)), {
			frequency = 2,
		}))

		if self.currentIndex == self.targetIndex then
			self.updateParent()
		end
	end

	function self.updateIndexByInputPosition(position)
		local props = self.props
		if self.scrollRef.current then
			local scrollingAxis = self.state.scrollingAxis

			local absolutePosition = self.scrollRef.current.AbsolutePosition
			local absoluteSize = self.scrollRef.current.AbsoluteSize
			local entrySizeOnScrollingAxis = props.entrySizeOnScrollingAxis

			local v
			if
				position.X > absolutePosition.X
				and position.X < absolutePosition.X + absoluteSize.X
				and position.Y > absolutePosition.Y
				and position.Y < absolutePosition.Y + absoluteSize.Y
			then
				v = absolutePosition[scrollingAxis] - position[scrollingAxis]
			else
				v = -(self.targetIndex - 1) * entrySizeOnScrollingAxis
			end

			local centerIndex = self.getCenterIndexByPosition(v)

			self.updateTargetIndex({
				newTargetIndex = centerIndex,
				isSetByUserInput = true,
			})
		end
	end

	function self.updateIndexByScrollPositionAndOffset(value: number?)
		value = value or 0

		if self.scrollRef.current then
			local scrollingAxis = self.state.scrollingAxis
			local sum = self.scrollRef.current.Position[scrollingAxis].Offset + value
			local centerIndex = self.getCenterIndexByScrollPosition(sum)

			self.updateTargetIndex({
				newTargetIndex = centerIndex,
				isSetByUserInput = true,
			})
		end
	end

	function self.onInputBegan(_, input)
		local props = self.props
		local entries = props.entries
		local scrollingAxis = self.state.scrollingAxis

		if
			self.isMounted
			and object[input.UserInputType]
			and #entries > 0
			and input.UserInputState == Enum.UserInputState.Begin
		then
			self.recognizedInputBegan = true
			self.timeInputBegan = tick()
			self.inputPositionAtInputBegan = input.Position[scrollingAxis]
			self.inputPreviousPositionScrollingAxis = input.Position[scrollingAxis]

			self.motor:stop()
		end
	end

	function ScrollingPicker:restrictInputChangeDelta(z: number)
		local sign = if z > 0 then 1 else -1
		local min = math.min(
			math.abs(z),
			defineFastInt * ScrollingPicker.MOUSE_WHEEL_STEP_THRESHOLD
		)

		if min < ScrollingPicker.MOUSE_WHEEL_STEP_THRESHOLD then
			local base = min / ScrollingPicker.MOUSE_WHEEL_STEP_THRESHOLD
			local v = math.pow(base, exponent)
			local product = v * ScrollingPicker.MOUSE_WHEEL_STEP_THRESHOLD
			if FFlagScrollingPickerWheelFixes then
				return product * sign
			end
			return product
		end
		return min * sign
	end

	function self.onInputChanged(_, input)
		local props = self.props
		local entries = props.entries
		local entrySizeOnScrollingAxis = props.entrySizeOnScrollingAxis
		local scrollingAxis = self.state.scrollingAxis

		if input.UserInputType == Enum.UserInputType.MouseWheel then
			local z = input.Position.Z
			local restrictInputChangeDelta = ScrollingPicker:restrictInputChangeDelta(z)

			if (z < 0) ~= (self.scrollDeltaAccumulator < 0) then
				self.scrollDeltaAccumulator = 0
			end

			self.scrollDeltaAccumulator += restrictInputChangeDelta

			local flag = math.abs(self.scrollDeltaAccumulator) <= 4 * ScrollingPicker.MOUSE_WHEEL_STEP_THRESHOLD

			while math.abs(self.scrollDeltaAccumulator) >= ScrollingPicker.MOUSE_WHEEL_STEP_THRESHOLD do
				local sign = if self.scrollDeltaAccumulator > 0 then 1 else -1
				self.updateTargetIndex({
					newTargetIndex = self.targetIndex - sign,
					isSetByUserInput = true,
					otterAnimationType = "spring",
				})
				self.scrollDeltaAccumulator -= ScrollingPicker.MOUSE_WHEEL_STEP_THRESHOLD * sign
				if flag then
					if FFlagScrollingPickerWheelFixes then
						task.wait(duration / 1000)
						if not self.isMounted then
							return
						end
					else
						task.wait(duration)
					end
				end
			end
			return
		end

		if self.recognizedInputBegan then
			local difference = input.Position[scrollingAxis] - self.inputPreviousPositionScrollingAxis
			if self.scrollRef.current then
				local position = self.scrollRef.current.Position
				local v = position[scrollingAxis].Offset + difference
				local minTargetIndex = math.max(1, props.minTargetIndex or 1)
				v = math.min(-(entrySizeOnScrollingAxis * (minTargetIndex - 1)), v)
				v = math.max(v, -(entrySizeOnScrollingAxis * (#entries - 1)))

				self.motor:setGoal(Otter.instant(v))
			end

			self.inputChanged = true
			self.inputPreviousPositionScrollingAxis = input.Position[scrollingAxis]
		end
	end

	function self.onInputEnded(_, p)
		local scrollingAxis = self.state.scrollingAxis

		if self.recognizedInputBegan then
			local difference = p.Position[scrollingAxis] - self.inputPositionAtInputBegan

			if self.inputChanged and math.abs(difference) > 1.5 then
				local elapsed = tick() - self.timeInputBegan
				if elapsed < 0.3 then
					local ratio = p.Delta[scrollingAxis] / elapsed
					self.updateIndexByScrollPositionAndOffset(ratio)
				else
					self.updateIndexByScrollPositionAndOffset(0)
				end
			else
				self.updateIndexByInputPosition(p.Position)
			end
		end

		self.recognizedInputBegan = false
		self.inputChanged = false
	end

	function self.onSelectionGained(newTargetIndex: number)
		self.isEntrySelected = true
		self.updateTargetIndex({
			newTargetIndex = newTargetIndex,
			isSetByUserInput = true,
			otterAnimationType = "instant",
		})
	end

	function self.onSelectionLost()
		self.isEntrySelected = false
	end
end

function ScrollingPicker:didMount()
	self.updateParent()

	self.motor = Otter.createSingleMotor(0)
	self.motor:onStep(function(offset)
		if self.scrollRef.current then
			local scrollingAxis = self.state.scrollingAxis
			local subAxis = self.state.subAxis

			local scrollDirection = self.state.scrollDirection
			local position = self.scrollRef.current.Position

			local udim
			if scrollDirection == ScrollingPickerDirection.Horizontal then
				udim = UDim2.new(UDim.new(position[scrollingAxis].Scale, offset), position[subAxis])
			else
				udim = UDim2.new(position[subAxis], UDim.new(position[scrollingAxis].Scale, offset))
			end

			self.scrollRef.current.Position = udim
		end
	end)

	self.motor:onComplete(function()
		local props = self.props
		if props.onAnimationComplete then
			props.onAnimationComplete()
		end
	end)

	self.updateTargetIndex({
		newTargetIndex = self.targetIndex,
		isSetByUserInput = false,
		otterAnimationType = "instant",
	})

	self.isMounted = true
end

function ScrollingPicker:willUnmount()
	self.isMounted = false
	self.motor:destroy()
end

function ScrollingPicker:didUpdate(p)
	local props = self.props
	local parentSpecifiedTarget = props.parentSpecifiedTarget
	local entrySizeOnScrollingAxis = props.entrySizeOnScrollingAxis

	local flag = entrySizeOnScrollingAxis ~= p.entrySizeOnScrollingAxis
		or parentSpecifiedTarget ~= self.targetIndex and parentSpecifiedTarget ~= p.parentSpecifiedTarget

	if flag then
		local newTargetIndex = parentSpecifiedTarget or self.targetIndex

		self.updateTargetIndex({
			newTargetIndex = newTargetIndex,
			isSetByUserInput = false,
		})
	end
end

function ScrollingPicker:render()
	local props = self.props
	return withStyle(function(_)
		local layoutOrder = props.layoutOrder
		local size = props.size
		local entries = props.entries
		local entrySizeOnScrollingAxis = props.entrySizeOnScrollingAxis
		local clipsDescendants = props.clipsDescendants
		local scrollDirection = self.state.scrollDirection
		local getEntryWrapperProps = props.getEntryWrapperProps
		local fitAxis, fillDirection, udim, udim_2, udim_3

		if scrollDirection == ScrollingPickerDirection.Horizontal then
			fitAxis = FitChildren.FitAxis.Width
			fillDirection = Enum.FillDirection.Horizontal
			udim = UDim2.new(0, entrySizeOnScrollingAxis, 1, 0)
			udim_2 = UDim2.new(0, 0, 1, 0)
			udim_3 = UDim2.new(0.5, -entrySizeOnScrollingAxis / 2, 0, 0)
		else
			fitAxis = FitChildren.FitAxis.Height
			fillDirection = Enum.FillDirection.Vertical
			udim = UDim2.new(1, 0, 0, entrySizeOnScrollingAxis)
			udim_2 = UDim2.new(1, 0, 0, 0)
			udim_3 = UDim2.new(0, 0, 0.5, -entrySizeOnScrollingAxis / 2)
		end

		local children = {}

		for layoutOrder2, entry in ipairs(entries) do
			local props2 = {
				Interactable = layoutOrder2 == self.targetIndex and self.isEntrySelected,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Text = "",
				Selectable = math.abs(self.targetIndex - layoutOrder2) < 2,
				[Roact.Ref] = if layoutOrder2 == self.targetIndex then self.targetEntryRef else nil,
				[Roact.Event.SelectionGained] = function()
					self.onSelectionGained(layoutOrder2)
				end,
				[Roact.Event.SelectionLost] = self.onSelectionLost,
				[Roact.Event.Activated] = props.onEntryActivated,
			}

			if getEntryWrapperProps then
				props2 = Cryo.Dictionary.join(props2, getEntryWrapperProps(entry))
			end

			props2 = Cryo.Dictionary.join(props2, {
				Size = udim,
				LayoutOrder = layoutOrder2,
			})

			table.insert(
				children,
				Roact.createElement("TextButton", props2, { props.renderEntry(entry) })
			)
		end

		table.insert(
			children,
			Roact.createElement("UIListLayout", {
				FillDirection = fillDirection,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				SortOrder = Enum.SortOrder.LayoutOrder,
			})
		)

		return Roact.createElement("Frame", {
			LayoutOrder = layoutOrder,
			Size = if self.shouldExpandTapTarget then size + UDim2.new(0, 0, 0, self.tapTargetExpansionSize) else size,
			BorderSizePixel = 0,
			BackgroundTransparency = 1,
			ClipsDescendants = clipsDescendants,
			SelectionGroup = true,
			SelectionBehaviorUp = Enum.SelectionBehavior.Stop,
			SelectionBehaviorDown = Enum.SelectionBehavior.Stop,
			[Roact.Event.InputBegan] = self.onInputBegan,
			[Roact.Event.InputChanged] = self.onInputChanged,
			[Roact.Event.InputEnded] = self.onInputEnded,
		}, {
			CenterPosition = if self.shouldExpandTapTarget
				then Roact.createElement("Frame", {
					Size = size,
					AutomaticSize = Enum.AutomaticSize.X,
					ClipsDescendants = true,
					BorderSizePixel = 0,
					BackgroundTransparency = 1,
				}, {
					CenterPosition = Roact.createElement("Frame", {
						Size = udim_2,
						Position = udim_3,
						BorderSizePixel = 0,
						BackgroundTransparency = 1,
					}, {
						AnimatedSlidingList = Roact.createElement(FitChildren.FitFrame, {
							Size = udim_2,
							fitAxis = fitAxis,
							BorderSizePixel = 0,
							BackgroundTransparency = 1,
							[Roact.Ref] = self.scrollRef,
							[Roact.Change.AbsolutePosition] = self.onScrollPositionChanged,
						}, children),
					}),
				})
				else Roact.createElement("Frame", {
					Size = udim_2,
					Position = udim_3,
					BorderSizePixel = 0,
					BackgroundTransparency = 1,
				}, {
					AnimatedSlidingList = Roact.createElement(FitChildren.FitFrame, {
						Size = udim_2,
						fitAxis = fitAxis,
						BorderSizePixel = 0,
						BackgroundTransparency = 1,
						[Roact.Ref] = self.scrollRef,
						[Roact.Change.AbsolutePosition] = self.onScrollPositionChanged,
					}, children),
				}),
		})
	end)
end

return ScrollingPicker