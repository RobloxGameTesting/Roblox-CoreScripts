local CorePackages = game:GetService("CorePackages")
local GuiService = game:GetService("GuiService")

local InGameMenuDependencies = require(CorePackages.Packages.InGameMenuDependencies)
local Roact = InGameMenuDependencies.Roact
local t = InGameMenuDependencies.t

local parent = script.Parent.Parent.Parent

local InputLabel = require(script.Parent.InputLabel)
local SliderWithInput = require(parent.Components.SliderWithInput)

local SliderEntry = Roact.PureComponent:extend("SliderEntry")
SliderEntry.validateProps = t.strictInterface({
	LayoutOrder = t.integer,
	labelKey = t.string,
	min = t.number,
	max = t.number,
	stepInterval = t.number,
	keyboardInputStepInterval = t.optional(t.numberPositive),
	value = t.number,
	disabled = t.optional(t.boolean),
	valueChanged = t.callback,
	canCaptureFocus = t.optional(t.boolean),
	isMenuOpen = t.optional(t.boolean),
	buttonRef = t.optional(t.table),
})

function SliderEntry:init()
	self.state = { isFrameSelectable = true }
end

function SliderEntry:render()
	local buttonRef = self.props.buttonRef or Roact.createRef()
	return Roact.createElement("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 92),
		LayoutOrder = self.props.LayoutOrder,

		Selectable = self.state.isFrameSelectable,
		[Roact.Event.SelectionGained] = function()
			GuiService.SelectedCoreObject = buttonRef:getValue()
			self:setState({ isFrameSelectable = false })
		end,
	}, {
		Padding = Roact.createElement("UIPadding", {
			PaddingLeft = UDim.new(0, 24),
			PaddingTop = UDim.new(0, 12),
			PaddingRight = UDim.new(0, 30),
			PaddingBottom = UDim.new(0, 24),
		}),
		Label = Roact.createElement(InputLabel, {
			Size = UDim2.new(1, 0, 0, 24),
			localizationKey = self.props.labelKey,
			Position = UDim2.new(0, 0, 0, 0),
			AnchorPoint = Vector2.new(0, 0),
		}),
		Slider = Roact.createElement(SliderWithInput, {
			min = self.props.min,
			max = self.props.max,
			stepInterval = self.props.stepInterval,
			keyboardInputStepInterval = self.props.keyboardInputStepInterval,
			value = self.props.value,
			Position = UDim2.new(0, 0, 0, 32),
			disabled = self.props.disabled,
			valueChanged = self.props.valueChanged,
			canCaptureFocus = self.props.canCaptureFocus,
			isMenuOpen = self.props.isMenuOpen,
			sliderDotRef = buttonRef,
			onSelectionLost = function()
				self:setState({ isFrameSelectable = true })
			end,
			onSelectionGained = function()
				self:setState({ isFrameSelectable = false })
			end,
		}),
	})
end

return SliderEntry