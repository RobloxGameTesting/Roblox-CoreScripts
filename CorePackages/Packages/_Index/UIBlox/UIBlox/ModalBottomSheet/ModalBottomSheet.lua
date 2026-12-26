local parent = script.Parent.Parent
local parent2 = parent.Parent

local Otter = require(parent2.Otter)
local Roact = require(parent2.Roact)
local Cryo = require(parent2.Cryo)
local t = require(parent2.t)
local withStyle = require(parent2.UIBlox.Core.Style.withStyle)
local ModalBottomSheetButton = require(script.Parent.ModalBottomSheetButton)

local ModalBottomSheet = Roact.PureComponent:extend("ModalBottomSheet")

local options = {
	frequency = 4,
	dampingRatio = 1,
}

ModalBottomSheet.validateProps = t.strictInterface({
	buttonModels = t.array(t.table),

	screenWidth = t.number,

	onDismiss = t.callback,

	showImages = t.optional(t.boolean),

	bottomGap = t.optional(t.number),
	sheetContentXSize = t.optional(t.UDim),
	sheetContentXPosition = t.optional(t.UDim),
})

ModalBottomSheet.defaultProps = {
	bottomGap = 0,
	showImages = true,
	sheetContentXSize = UDim.new(1, 0),
	sheetContentXPosition = UDim.new(0, 0),
}

function ModalBottomSheet:init()
	self.motor = Otter.createSingleMotor(0)
	self.ref = Roact.createRef()
	self.active = true
end

function ModalBottomSheet:render()
	local sheetContentXPosition = self.props.sheetContentXPosition
	local sheetContentXSize = self.props.sheetContentXSize

	self.sheetHeight = #self.props.buttonModels * 56
	if #self.props.buttonModels >= 7 then
		self.sheetHeight = 420
	end
	local children = {}
	for layoutOrder, buttonModel in ipairs(self.props.buttonModels) do
		local joined = Cryo.Dictionary.join(buttonModel, {
			hasRoundTop = layoutOrder == 1,
			hasRoundBottom = layoutOrder == #self.props.buttonModels,
			isFixed = self.props.screenWidth > 600,
			elementHeight = 56,
			showImage = self.props.showImages,
			LayoutOrder = layoutOrder,
			onActivatedAndDismissed = function(p)
				if buttonModel.onActivated then
					buttonModel.onActivated(p)
				end
				if not buttonModel.stayOnActivated then
					self.props.onDismiss()
				end
			end,
		})

		children["button " .. layoutOrder] = Roact.createElement(ModalBottomSheetButton, joined)
	end

	children.layout = Roact.createElement("UIListLayout", {
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		FillDirection = Enum.FillDirection.Vertical,
		SortOrder = Enum.SortOrder.LayoutOrder,
	})

	return withStyle(function(p)
		return Roact.createElement("Frame", {
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
		}, {
			Background = Roact.createElement("TextButton", {
				ZIndex = 0,
				AutoButtonColor = false,
				BackgroundColor3 = p.Theme.Overlay.Color,
				BackgroundTransparency = p.Theme.Overlay.Transparency,
				BorderSizePixel = 0,
				Selectable = false,
				Size = UDim2.new(1, 0, 1, 0),
				Text = "",
				[Roact.Event.Activated] = function()
					self.active = false
					self.motor:setGoal(Otter.spring(0, options))
				end,
			}),
			SheetContent = Roact.createElement("ScrollingFrame", {
				BackgroundTransparency = 1,
				Size = UDim2.new(sheetContentXSize.Scale, sheetContentXSize.Offset, 0, self.sheetHeight),
				Position = UDim2.new(sheetContentXPosition.Scale, sheetContentXPosition.Offset, 1, 0),
				Selectable = false,
				ScrollBarThickness = 0,
				CanvasSize = UDim2.new(
					sheetContentXSize.Scale,
					sheetContentXSize.Offset,
					0,
					#self.props.buttonModels * 56
				),
				ClipsDescendants = true,
				[Roact.Ref] = self.ref,
			}, children),
		})
	end)
end

function ModalBottomSheet:didMount()
	local sheetContentXPosition = self.props.sheetContentXPosition
	self.motor:onStep(function(x)
		if self.ref.current then
			self.ref.current.Position = UDim2.new(
				sheetContentXPosition.Scale,
				sheetContentXPosition.Offset,
				1,
				-(self.sheetHeight + self.props.bottomGap) * x
			)
		end
	end)
	self.motor:setGoal(Otter.spring(1, options))
	self.motor:onComplete(function()
		if not self.active then
			self.props.onDismiss()
		end
	end)
	self.motor:start()
end

function ModalBottomSheet:willUnmount()
	self.motor:destroy()
end

return ModalBottomSheet