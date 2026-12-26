local AuthCommon = script:FindFirstAncestor("AuthCommon")
local parent = AuthCommon.Parent

local Cryo = require(parent.Cryo)
local Roact = require(parent.Roact)
local Immutable = require(parent.AppCommonLib).Immutable
local Symbol = require(parent.AppCommonLib).Symbol

local FitChildren = {}

FitChildren.FitAxis = {
	Width = Symbol.named("Width"),
	Height = Symbol.named("Height"),
	Both = Symbol.named("Both"),
}

function FitChildren.wrap(p)
	local extended = Roact.PureComponent:extend(("FitChildren(%s)"):format(tostring(p)))

	function extended:disconnectSignals()
		for _, signal in ipairs(self.signals) do
			signal:Disconnect()
		end
	end

	function extended:resize()
		local props = self.props
		local fitFields = props.fitFields
		if not fitFields then
			if props.fitAxis then
				fitFields = { Size = props.fitAxis }
			else
				fitFields = { Size = FitChildren.FitAxis.Both }
			end
		end

		self:disconnectSignals()
		self.signals = {}

		local current = self.ref.current
		if current == nil then
			return
		end

		local uiGridStyleLayout = current:FindFirstChildWhichIsA("UIGridStyleLayout")
		if uiGridStyleLayout then
			local function update() -- 1 equivalent call inferred from this helper
				local absoluteContentSize = uiGridStyleLayout.AbsoluteContentSize
				self:applyFit(fitFields, absoluteContentSize.x, absoluteContentSize.y)
			end
			local absoluteContentSizeChangedConnection = uiGridStyleLayout:GetPropertyChangedSignal("AbsoluteContentSize")
				:Connect(update)
			table.insert(self.signals, absoluteContentSizeChangedConnection)
			update() -- inferred equivalent call
		else
			self:resizeFromChildren(fitFields)

			local children = current:GetChildren()
			for _, guiBase2d in ipairs(children) do
				if guiBase2d:IsA("GuiBase2d") then
					local sizeChangedConnection = guiBase2d:GetPropertyChangedSignal("Size"):Connect(function()
						self:resizeFromChildren(fitFields)
					end)
					table.insert(self.signals, sizeChangedConnection)
					local positionChangedConnection = guiBase2d:GetPropertyChangedSignal("Position"):Connect(function()
						self:resizeFromChildren(fitFields)
					end)
					table.insert(self.signals, positionChangedConnection)
				end
			end
		end
	end

	function extended:resizeFromChildren(fitFields)
		local current = self.ref.current
		if current == nil then
			return
		end

		local absolutePosition = current.AbsolutePosition
		local children = current:GetChildren()
		local maxX = 0
		local maxY = 0
		for _, guiBase2d in ipairs(children) do
			if guiBase2d:IsA("GuiBase2d") then
				local absoluteSize = guiBase2d.AbsoluteSize
				local absolutePosition2 = guiBase2d.AbsolutePosition

				maxX = math.max(maxX, absolutePosition2.x - absolutePosition.x + absoluteSize.x)
				maxY = math.max(maxY, absolutePosition2.y - absolutePosition.y + absoluteSize.y)
			end
		end
		self:applyFit(fitFields, maxX, maxY)
	end

	function extended:applyFit(fitFields, p: number, p2: number)
		local props = self.props
		local current = self.ref.current
		if current == nil then
			return
		end

		local uiPadding = current:FindFirstChildOfClass("UIPadding")
		local size = props.Size or UDim2.new(0, 0, 0, 0)
		local width = FitChildren.FitAxis.Width
		local height = FitChildren.FitAxis.Height

		local function calculateAxis(item, value, p: number, udim: UDim, key: string, key2: string)
			local flag = item == value or item == FitChildren.FitAxis.Both
			local scale
			local v
			if flag then
				scale = 0
				if uiPadding then
					local sum = uiPadding[key].Scale + uiPadding[key2].Scale
					local sum2 = uiPadding[key].Offset + uiPadding[key2].Offset
					if sum == 1 then
						error("Can not apply FitChildren to a component with 100% padding width")
					else
						v = (p + sum2) / (1 - sum)
					end
				else
					v = p
				end
			else
				scale = udim.Scale
				v = udim.Offset
			end
			return scale, v
		end

		for k, fitField in pairs(fitFields) do
			local xScale, xOffset = calculateAxis(fitField, width, p, size.X, "PaddingLeft", "PaddingRight")
			local yScale, yOffset = calculateAxis(fitField, height, p2, size.Y, "PaddingTop", "PaddingBottom")

			current[k] = UDim2.new(xScale, xOffset, yScale, yOffset)
		end
	end

	function extended:init()
		self.signals = {}

		local forwardRef = self.props.forwardRef

		assert(
			type(forwardRef) ~= "function",
			("%s does not support function ref forwarding"):format(tostring(extended))
		)

		self.ref = forwardRef or Roact.createRef()
	end

	function extended:render()
		local props = Immutable.RemoveFromDictionary(self.props, "fitAxis", "fitFields", "forwardRef")
		props[Roact.Ref] = self.ref

		return Roact.createElement(p, props)
	end

	function extended:didMount()
		self:resize()
	end

	function extended:didUpdate()
		self:resize()
	end

	function extended:willUnmount()
		self:disconnectSignals()
	end

	return Roact.forwardRef(function(p, forwardRef)
		return Roact.createElement(
			extended,
			Cryo.Dictionary.join(p, { forwardRef = forwardRef })
		)
	end)
end

FitChildren.FitFrame = FitChildren.wrap("Frame")
FitChildren.FitScrollingFrame = FitChildren.wrap("ScrollingFrame")
FitChildren.FitTextButton = FitChildren.wrap("TextButton")

return FitChildren