local CorePackages = game:GetService("CorePackages")
local TextService = game:GetService("TextService")
local Roact = require(CorePackages.Packages.Roact)

local Components = script.Parent.Parent.Components
local LabeledCheckbox = require(Components.LabeledCheckbox)
local CheckboxDropdown = require(Components.CheckboxDropdown)

local Constants = require(script.Parent.Parent.Constants)
local CheckboxHeight = Constants.UtilityBarFormatting.CheckboxHeight
local v = Constants.UtilityBarFormatting.CheckboxInnerPadding * 2
local FilterUnfilled = Constants.Image.FilterUnfilled
local FilterFilled = Constants.Image.FilterFilled

local CheckboxContainer = Roact.PureComponent:extend("CheckboxContainer")

function CheckboxContainer:init()
	function self.onCheckboxClicked(a, b)
		local onCheckboxChanged = self.props.onCheckboxChanged
		onCheckboxChanged(a, b)
	end

	function self.onCheckboxExpanded(_, input)
		if
			input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch and input.UserInputState == Enum.UserInputState.End
		then
			self:setState({ expanded = true })
		end
	end

	function self.onCloseCheckbox(_, input)
		if
			input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch and input.UserInputState == Enum.UserInputState.End
		then
			self:setState({ expanded = false })
		end
	end

	if not self.props.orderedCheckboxState then
		warn("CheckboxContainer must be passed a list of Box Names or else it only creates an empty frame")
	end

	local textWidths = {}
	local minFullLength = 0
	local numCheckboxes = 0
	for i, state in ipairs(self.props.orderedCheckboxState) do
		local textSize = TextService:GetTextSize(
			state.name,
			Constants.DefaultFontSize.UtilBar,
			Constants.Font.UtilBar,
			Vector2.new(0, 0)
		)
		textWidths[i] = textSize.X
		minFullLength = minFullLength + textSize.X + CheckboxHeight + v
		numCheckboxes += 1
	end

	self.ref = Roact.createRef()

	self.state = {
		expanded = false,
		textWidths = textWidths,
		numCheckboxes = numCheckboxes,
		minFullLength = minFullLength,
	}
end

function CheckboxContainer:render()
	local children = {}
	local frameWidth = self.props.frameWidth
	local frameHeight = self.props.frameHeight
	local pos = self.props.pos

	local layoutOrder = self.props.layoutOrder
	local orderedCheckboxState = self.props.orderedCheckboxState

	local minFullLength = self.state.minFullLength
	local expanded = self.state.expanded
	local numCheckboxes = self.state.numCheckboxes

	local v = false
	for layoutOrder2, state in ipairs(orderedCheckboxState) do
		children[state.name] = Roact.createElement(LabeledCheckbox, {
			name = state.name,
			font = Constants.Font.UtilBar,
			fontSize = Constants.DefaultFontSize.UtilBar,
			checkboxHeight = CheckboxHeight,
			frameHeight = frameHeight,
			layoutOrder = layoutOrder2,
			isSelected = state.state,
			selectedColor = Constants.Color.SelectedBlue,
			unselectedColor = Constants.Color.UnselectedGray,

			onCheckboxClicked = self.onCheckboxClicked,
		})
		v = v or state.state
	end

	if frameWidth < minFullLength then
		children.CheckboxLayout = Roact.createElement("UIListLayout", {
			HorizontalAlignment = Enum.HorizontalAlignment.Left,
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Top,
			FillDirection = Enum.FillDirection.Vertical,
		})

		local v2 = self.ref.current and expanded
		local udim
		if v2 then
			local absolutePosition = self.ref.current.AbsolutePosition

			udim = UDim2.new(0, absolutePosition.X, 0, absolutePosition.Y + frameHeight + 3)
		end

		return Roact.createElement("ImageButton", {
			Size = UDim2.new(0, frameHeight, 0, frameHeight),
			LayoutOrder = layoutOrder,
			Image = v2 and FilterFilled or FilterUnfilled,
			BackgroundTransparency = 1,
			BorderColor3 = Constants.Color.Text,

			[Roact.Event.InputEnded] = self.onCheckboxExpanded,
			[Roact.Ref] = self.ref,
		}, {
			DropDown = v2 and Roact.createElement(CheckboxDropdown, {
				absolutePosition = udim,
				frameWidth = frameWidth,
				elementHeight = frameHeight,
				numElements = numCheckboxes,
				onCloseCheckbox = self.onCloseCheckbox,
			}, children),
		})
	end
	children.CheckboxLayout = Roact.createElement("UIListLayout", {
		HorizontalAlignment = Enum.HorizontalAlignment.Left,
		SortOrder = Enum.SortOrder.LayoutOrder,
		VerticalAlignment = Enum.VerticalAlignment.Top,
		FillDirection = Enum.FillDirection.Horizontal,
	})

	return Roact.createElement("Frame", {
		Size = UDim2.new(0, frameWidth, 0, frameHeight),
		Position = pos,
		BackgroundTransparency = 1,
		LayoutOrder = layoutOrder,
	}, children)
end

return CheckboxContainer