local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent

local Roact = require(parent4.Roact)
local React = require(parent4.React)
local Cryo = require(parent4.Cryo)
local RoactGamepad = require(parent4.RoactGamepad)
local t = require(parent4.t)

local FitFrame = require(parent4.FitFrame)
local FitFrameOnAxis = FitFrame.FitFrameOnAxis

local Button = require(parent.Button)
local ComboButton = require(parent.ComboButton)
local IconButton = require(parent.IconButton)
local TextButton = require(parent.TextButton)
local ButtonType = require(parent.Enum.ButtonType)

local withStyle = require(parent3.Core.Style.withStyle)
local IconSize = require(parent2.ImageSet.Enum.IconSize)
local getPageMargin = require(parent2.Container.getPageMargin)
local Constants = require(parent2.Style.Constants)

local UIBloxConfig = require(parent3.UIBloxConfig)

local ActionBar = Roact.PureComponent:extend("ActionBar")

function ActionBar:init()
	self.buttonRefs = self.props.isRoactGamepadEnabled and RoactGamepad.createRefCache() or {}

	self.state = { frameWidth = 0 }

	self.frameRef = self.props.frameRef or Roact.createRef()

	function self.updateFrameSize(guiObject)
		local x = guiObject.AbsoluteSize.X
		if x ~= self.state.frameWidth then
			self:setState({ frameWidth = x })
		end

		if self.props.onAbsoluteSizeChanged then
			self.props.onAbsoluteSizeChanged(guiObject.AbsoluteSize)
		end
	end

	function self.getGamepadNextSelectionLeft(layoutOrder, _)
		return layoutOrder > 1 and self.buttonRefs[layoutOrder - 1] or nil
	end

	function self.getGamepadNextSelectionRight(layoutOrder, p)
		return layoutOrder < p and self.buttonRefs[layoutOrder + 1] or nil
	end
end

ActionBar.validateProps = t.strictInterface({
	button = t.optional(
		t.union(
			t.strictInterface({ props = Button.validateProps }),
			t.strictInterface({ props = ComboButton.validateProps })
		)
	),

	buttonOverride = t.optional(t.table),

	iconSize = t.optional(t.number),

	buttonHeight = t.optional(t.number),

	buttonPadding = t.optional(t.number),

	enableButtonAtStart = t.optional(t.boolean),

	icons = t.optional(t.array(t.strictInterface({ props = IconButton.validateProps }))),

	marginOverride = t.optional(t.strictInterface({
		left = t.number,
		right = t.number,
		top = t.number,
		bottom = t.number,
	})),

	horizontalAlignment = t.optional(t.enum(Enum.HorizontalAlignment)),

	onAbsoluteSizeChanged = t.optional(t.callback),

	[Roact.Children] = t.optional(t.table),

	NextSelectionLeft = t.optional(t.table),
	NextSelectionRight = t.optional(t.table),
	NextSelectionUp = t.optional(t.table),
	NextSelectionDown = t.optional(t.table),
	frameRef = t.optional(t.table),

	textButtons = t.optional(t.array(t.strictInterface({ props = TextButton.validateProps }))),

	isRoactGamepadEnabled = t.optional(t.boolean),

	testId = t.optional(t.string),
})

ActionBar.defaultProps = {
	horizontalAlignment = Enum.HorizontalAlignment.Center,
	iconSize = 36,
	buttonHeight = 48,
	buttonPadding = 12,
	isRoactGamepadEnabled = true,
	testId = "--uiblox-action-bar",
}

function ActionBar:render()
	return withStyle(function(_)
		local pageMargin = getPageMargin(self.state.frameWidth)
		local difference = self.state.frameWidth - pageMargin * 2
		local medium = IconSize.Medium

		local marginOverride
		if self.props.marginOverride then
			marginOverride = self.props.marginOverride
		else
			marginOverride = {
				left = pageMargin,
				right = pageMargin,
				top = 0,
				bottom = Constants.Layout.ActionBar.PositionOffset,
			}
		end

		local len = 0
		if self.props.icons and #self.props.icons then
			len = #self.props.icons
		end

		local len2 = 0
		if self.props.textButtons and #self.props.textButtons then
			len2 = #self.props.textButtons
		end

		local v
		if
			self.props.button ~= nil
			or UIBloxConfig.enableActionBarButtonOverride and self.props.buttonOverride ~= nil
		then
			v = 1
		else
			v = 0
		end

		local flag = self.props.enableButtonAtStart == true and v ~= 0
		local sum = len2 + len + v
		local children = {}

		if len ~= 0 then
			for i, icon in ipairs(self.props.icons) do
				local layoutOrder = flag and i + v or i
				local v2 = {
					layoutOrder = layoutOrder,
					iconSize = medium,
				}
				local joined = Cryo.Dictionary.join(v2, icon.props)

				if not self.props.isRoactGamepadEnabled then
					self.buttonRefs[layoutOrder] = self.buttonRefs[layoutOrder] or Roact.createRef()
				end

				local children2 = children
				local createElement = Roact.createElement
				local frame = if self.props.isRoactGamepadEnabled then RoactGamepad.Focusable.Frame else "Frame"
				local props = {}
				props.key = "Button" .. tostring(layoutOrder)
				props.Size = UDim2.fromOffset(self.props.iconSize, self.props.iconSize)
				props.BackgroundTransparency = 1
				props[Roact.Ref] = self.buttonRefs[layoutOrder]
				props.NextSelectionUp = nil
				props.NextSelectionDown = nil
				props.NextSelectionLeft = self.getGamepadNextSelectionLeft(layoutOrder, sum)
				props.NextSelectionRight = self.getGamepadNextSelectionRight(layoutOrder, sum)
				local inputBindings

				if self.props.isRoactGamepadEnabled then
					inputBindings = {
						Activated = joined.onActivated and RoactGamepad.Input.onBegin(
							Enum.KeyCode.ButtonA,
							joined.onActivated
						) or nil,
					}
				else
					inputBindings = nil
				end

				props.inputBindings = inputBindings

				props[React.Tag] = if self.props.testId then `data-testid={self.props.testId}--icon-button` else nil
				table.insert(
					children2,
					createElement(frame, props, {
						Icon = Roact.createElement(IconButton, joined),
					})
				)
			end
		end

		if len2 ~= 0 then
			for i, textButton in ipairs(self.props.textButtons) do
				local layoutOrder = (if flag then i + v else i) + len

				local v2 = { layoutOrder = layoutOrder }
				local joined = Cryo.Dictionary.join(v2, textButton.props)

				if not self.props.isRoactGamepadEnabled then
					self.buttonRefs[layoutOrder] = self.buttonRefs[layoutOrder] or Roact.createRef()
				end

				local children2 = children
				local createElement = Roact.createElement
				local frame = if self.props.isRoactGamepadEnabled then RoactGamepad.Focusable.Frame else "Frame"
				local buttonRefsByRef = {}
				buttonRefsByRef.key = "Button" .. tostring(layoutOrder)
				buttonRefsByRef.Size = UDim2.fromOffset(0, self.props.iconSize)
				buttonRefsByRef.AutomaticSize = Enum.AutomaticSize.X
				buttonRefsByRef.BackgroundTransparency = 1
				buttonRefsByRef[Roact.Ref] = self.buttonRefs[layoutOrder]
				buttonRefsByRef.NextSelectionUp = nil
				buttonRefsByRef.NextSelectionDown = nil
				buttonRefsByRef.NextSelectionLeft = self.getGamepadNextSelectionLeft(layoutOrder, sum)
				buttonRefsByRef.NextSelectionRight = self.getGamepadNextSelectionRight(layoutOrder, sum)
				local inputBindings

				if self.props.isRoactGamepadEnabled then
					inputBindings = {
						Activated = joined.onActivated and RoactGamepad.Input.onBegin(
							Enum.KeyCode.ButtonA,
							joined.onActivated
						) or nil,
					}
				else
					inputBindings = nil
				end

				buttonRefsByRef.inputBindings = inputBindings
				table.insert(
					children2,
					createElement(frame, buttonRefsByRef, {
						TextButton = Roact.createElement(TextButton, joined),
					})
				)
			end
		end

		if v ~= 0 then
			local udim = UDim2.fromOffset(
				difference - len * (self.props.iconSize + self.props.buttonPadding),
				self.props.buttonHeight
			)
			local layoutOrder = if flag then 1 else len + 1

			local result
			local joined
			if not UIBloxConfig.enableActionBarButtonOverride or not self.props.buttonOverride then
				result = ComboButton.validateProps(self.props.button.props)
				local v2 = {
					layoutOrder = layoutOrder,
					size = udim,
				}
				joined = Cryo.Dictionary.join(v2, self.props.button.props)

				if not result and joined.buttonType == nil then
					if len == 0 then
						joined.buttonType = ButtonType.PrimarySystem
					else
						joined.buttonType = ButtonType.PrimaryContextual
					end
				end
			end

			if not self.props.isRoactGamepadEnabled then
				self.buttonRefs[layoutOrder] = self.buttonRefs[layoutOrder] or Roact.createRef()
			end

			local children2 = children
			local index = if flag then 1 else sum
			local createElement = Roact.createElement
			local frame = if self.props.isRoactGamepadEnabled then RoactGamepad.Focusable.Frame else "Frame"
			local props = {}
			props.key = "Button" .. layoutOrder
			props.Size = udim
			props.BackgroundTransparency = 1
			props[Roact.Ref] = self.buttonRefs[layoutOrder]
			props.NextSelectionUp = nil
			props.NextSelectionDown = nil
			props.NextSelectionLeft = self.getGamepadNextSelectionLeft(layoutOrder, sum)
			props.NextSelectionRight = self.getGamepadNextSelectionRight(layoutOrder, sum)
			local inputBindings

			if self.props.isRoactGamepadEnabled then
				inputBindings = {
					Activated = if not (result or UIBloxConfig.enableActionBarButtonOverride and self.props.buttonOverride)
						then RoactGamepad.Input.onBegin(Enum.KeyCode.ButtonA, joined.onActivated)
						else nil,
				}
			else
				inputBindings = nil
			end

			props.inputBindings = inputBindings

			props[React.Tag] = if self.props.testId then `data-testid={self.props.testId}--primary-button` else nil
			table.insert(
				children2,
				index,
				createElement(frame, props, {
					Icon = if UIBloxConfig.enableActionBarButtonOverride and self.props.buttonOverride
						then self.props.buttonOverride
						else Roact.createElement(if result then ComboButton else Button, joined),
				})
			)
		end

		if self.props[Roact.Children] then
			children = self.props[Roact.Children]
		end

		return Roact.createElement(
			if self.props.isRoactGamepadEnabled then RoactGamepad.Focusable[FitFrameOnAxis] else FitFrameOnAxis,
			{
				BackgroundTransparency = 1,
				minimumSize = UDim2.new(1, 0, 0, self.props.buttonHeight),
				FillDirection = Enum.FillDirection.Horizontal,
				HorizontalAlignment = self.props.horizontalAlignment,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				Position = UDim2.new(0, 0, 1, 0),
				AnchorPoint = Vector2.new(0, 1),
				contentPadding = UDim.new(0, 12),
				[Roact.Ref] = self.frameRef,
				[Roact.Change.AbsoluteSize] = self.updateFrameSize,
				margin = marginOverride,
				NextSelectionLeft = self.props.NextSelectionLeft,
				NextSelectionRight = self.props.NextSelectionRight,
				NextSelectionUp = self.props.NextSelectionUp,
				NextSelectionDown = self.props.NextSelectionDown,
			},
			children
		)
	end)
end

function ActionBar:didMount()
	if self.frameRef.current then
		self.updateFrameSize(self.frameRef.current)
	end
end

local forwardRef = Roact.forwardRef(function(p, frameRef)
	return Roact.createElement(
		ActionBar,
		Cryo.Dictionary.join(p, { frameRef = frameRef })
	)
end)

forwardRef.validateProps = ActionBar.validateProps

return forwardRef