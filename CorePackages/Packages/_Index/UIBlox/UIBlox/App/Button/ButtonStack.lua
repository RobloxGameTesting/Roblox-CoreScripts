local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent

local Roact = require(parent4.Roact)
local Cryo = require(parent4.Cryo)
local RoactGamepad = require(parent4.RoactGamepad)
local t = require(parent4.t)

local Button = require(parent.Button)
local ButtonType = require(parent.Enum.ButtonType)
local GetTextSize = require(parent3.Core.Text.GetTextSize)
local withStyle = require(parent3.Core.Style.withStyle)

local FitFrame = require(parent4.FitFrame)
local FitFrameOnAxis = FitFrame.FitFrameOnAxis

local ButtonStack = Roact.PureComponent:extend("ButtonStack")

ButtonStack.validateProps = t.strictInterface({
	buttons = t.array(t.strictInterface({
		buttonType = t.optional(ButtonType.isEnumValue),
		props = Button.validateProps,

		isDefaultChild = t.optional(t.boolean),
	})),

	buttonHeight = t.optional(t.numberMin(0)),

	forcedFillDirection = t.optional(t.enum(Enum.FillDirection)),

	marginBetween = t.optional(t.numberMin(0)),

	minHorizontalButtonPadding = t.optional(t.numberMin(0)),

	disableRoactGamepadButtonSelection = t.optional(t.boolean),

	disableGamepadRefs = t.optional(t.boolean),

	NextSelectionLeft = t.optional(t.table),
	NextSelectionRight = t.optional(t.table),
	NextSelectionUp = t.optional(t.table),
	NextSelectionDown = t.optional(t.table),
	frameRef = t.optional(t.table),

	isRoactGamepadEnabled = t.optional(t.boolean),
})

ButtonStack.defaultProps = {
	buttonHeight = 36,
	marginBetween = 12,
	minHorizontalButtonPadding = 8,
	isRoactGamepadEnabled = true,
}

function ButtonStack:init()
	self.buttonRefs = RoactGamepad.createRefCache()

	self.state = { frameWidth = 0 }

	function self.updateFrameSize(guiObject)
		local x = guiObject.AbsoluteSize.X
		if x ~= self.state.frameWidth then
			self:setState({ frameWidth = x })
		end
	end
end

function ButtonStack:render()
	return withStyle(function(p)
		local font = p.Font
		local product = font.Body.RelativeSize * font.BaseSize

		local isRoactGamepadEnabled = self.props.isRoactGamepadEnabled

		local buttons = self.props.buttons
		local marginBetween = #buttons > 1 and self.props.marginBetween or 0
		local xOffset = self.state.frameWidth / #buttons - marginBetween * (#buttons - 1) / #buttons

		local flag = false
		local fillDirection
		local foundKey
		if self.props.forcedFillDirection then
			flag = self.props.forcedFillDirection == Enum.FillDirection.Vertical
			fillDirection = self.props.forcedFillDirection
		else
			for _, button in ipairs(buttons) do
				local textSize = GetTextSize(
					button.props.text or "",
					product,
					font.Body.Font,
					Vector2.new(self.state.frameWidth, self.props.buttonHeight),
					if button.props.buttonTextOverride then button.props.buttonTextOverride.RichText else false
				)
				if textSize.X > xOffset - 2 * self.props.minHorizontalButtonPadding then
					flag = true
					break
				end
			end
			fillDirection = flag and Enum.FillDirection.Vertical or Enum.FillDirection.Horizontal
		end

		local udim = flag and UDim2.new(1, 0, 0, self.props.buttonHeight)
			or UDim2.new(0, xOffset, 0, self.props.buttonHeight)

		local children = {}
		for key, button in ipairs(buttons) do
			local v = {
				key = tostring(key),
				layoutOrder = flag and #buttons - key or key,
				size = udim,
				buttonType = button.buttonType or ButtonType.Secondary,
				isRoactGamepadEnabled = isRoactGamepadEnabled,
			}
			local joined = Cryo.Dictionary.join(v, button.props)

			if button.isDefaultChild then
				foundKey = key
			end

			if not self.props.disableGamepadRefs and isRoactGamepadEnabled then
				local v2
				if self.props.disableRoactGamepadButtonSelection then
					v2 = { [Roact.Ref] = self.buttonRefs[key] }
				else
					v2 = {
						[Roact.Ref] = self.buttonRefs[key],
						NextSelectionUp = flag and key > 1 and self.buttonRefs[key - 1] or nil,
						NextSelectionDown = flag and key < #buttons and self.buttonRefs[key + 1] or nil,

						NextSelectionLeft = not flag and key > 1 and self.buttonRefs[key - 1] or nil,

						NextSelectionRight = not flag and key < #buttons and self.buttonRefs[key + 1] or nil,
					}
				end

				joined = Cryo.Dictionary.join(joined, v2)
			end
			table.insert(children, Roact.createElement(Button, joined))
		end

		return Roact.createElement(
			if isRoactGamepadEnabled then RoactGamepad.Focusable[FitFrameOnAxis] else FitFrameOnAxis,
			{
				BackgroundTransparency = 1,
				contentPadding = UDim.new(0, marginBetween),
				FillDirection = fillDirection,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				LayoutOrder = 3,
				minimumSize = UDim2.new(1, 0, 0, self.props.buttonHeight),
				[Roact.Ref] = self.props.frameRef,
				[Roact.Change.AbsoluteSize] = self.updateFrameSize,

				NextSelectionLeft = if isRoactGamepadEnabled then self.props.NextSelectionLeft else nil,
				NextSelectionRight = if isRoactGamepadEnabled then self.props.NextSelectionRight else nil,
				NextSelectionUp = if isRoactGamepadEnabled then self.props.NextSelectionUp else nil,
				NextSelectionDown = if isRoactGamepadEnabled then self.props.NextSelectionDown else nil,
				defaultChild = isRoactGamepadEnabled and foundKey and self.buttonRefs[foundKey] or nil,
			},
			children
		)
	end)
end

local forwardRef = Roact.forwardRef(function(p, frameRef)
	return Roact.createElement(ButtonStack, Cryo.Dictionary.join(p, { frameRef = frameRef }))
end)

forwardRef.validateProps = ButtonStack.validateProps

return forwardRef