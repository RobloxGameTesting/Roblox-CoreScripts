local GuiService = game:GetService("GuiService")

local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent

local Roact = require(parent4.Roact)
local t = require(parent4.t)

local withStyle = require(parent3.Core.Style.withStyle)
local BaseMenu = require(script.Parent.BaseMenu)
local validateButtonProps = require(script.Parent.validateButtonProps)
local validateColorInfo = require(parent3.Core.Style.Validator.validateColorInfo)

local DropdownMenuList = Roact.PureComponent:extend("DropdownMenuList")

DropdownMenuList.validateProps = t.strictInterface({
	buttonProps = validateButtonProps,
	zIndex = t.optional(t.integer),
	open = t.boolean,
	showDropShadow = t.boolean,
	fixedListHeight = t.optional(t.number),
	openPositionY = t.UDim,

	closeBackgroundVisible = t.optional(t.boolean),
	screenSize = t.Vector2,

	onDismiss = t.optional(t.callback),
	buttonSize = t.UDim2,
	menuListBackground = t.optional(validateColorInfo),

	enableTokenOverride = t.optional(t.boolean),
	selectionOrder = t.optional(t.number),
	menuPositionFixed = t.optional(t.boolean),
})

DropdownMenuList.defaultProps = {
	zIndex = 2,
	closeBackgroundVisible = false,
	showDropShadow = false,
	fixedListHeight = nil,
	menuListBackground = nil,
	enableTokenOverride = false,
	menuPositionFixed = false,
}

function DropdownMenuList:init()
	self:setState({
		absolutePosition = Vector2.new(0, 0),
		visible = false,
	})

	function self.setAbsolutePosition(guiObject)
		self:setState({ absolutePosition = guiObject.AbsolutePosition })
	end

	function self.dismissMenu()
		if self.state.visible then
			self:setState({ visible = false })
			self.props.onDismiss()
		end
	end
end

function DropdownMenuList:render()
	return withStyle(function(p)
		local topLeftInset, bottomRightInset = GuiService:GetGuiInset()
		local position = self.state.absolutePosition + topLeftInset

		local y = 0
		local v = 1
		local v2 = self.props.buttonSize.Y
		local x = self.props.buttonSize.X

		if self.state.absolutePosition.Y > self.props.screenSize.Y / 2 then
			y = 1
			v = -1
			v2 = UDim.new(0, 0)
		end

		local v3 = if v == 1 then v2 + self.props.openPositionY else v2 - self.props.openPositionY

		local udim = UDim2.new(0, 0, v3.Scale, v3.Offset)

		if self.props.screenSize.X < 640 and not self.props.menuPositionFixed then
			y = 1
			udim = UDim2.new(
				-self.props.buttonSize.X.Scale / 2,
				-position.X + self.props.screenSize.X / 2 - self.props.buttonSize.X.Offset / 2,
				0,
				self.props.screenSize.Y - position.Y - bottomRightInset.Y - 24
			)
		end

		local transparency = p.Theme.Overlay.Transparency
		if not self.props.closeBackgroundVisible then
			transparency = 1
		end

		return Roact.createElement("Frame", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			Visible = self.state.visible,
			ZIndex = self.props.zIndex,

			[Roact.Change.AbsolutePosition] = self.setAbsolutePosition,
		}, {
			Background = Roact.createElement("TextButton", {
				ZIndex = 1,
				Text = "",
				BorderSizePixel = 0,
				BackgroundColor3 = p.Theme.Overlay.Color,
				BackgroundTransparency = transparency,
				AutoButtonColor = false,
				Selectable = false,

				Position = UDim2.fromOffset(-position.X, -position.Y),
				Size = UDim2.fromOffset(self.props.screenSize.X, self.props.screenSize.Y),

				[Roact.Event.Activated] = self.dismissMenu,
			}),
			PositionFrame = Roact.createElement("Frame", {
				BackgroundTransparency = 1,
				Size = UDim2.fromScale(1, 1),
				Position = udim,
				ZIndex = 2,
			}, {
				BaseMenu = Roact.createElement(BaseMenu, {
					buttonProps = self.props.buttonProps,
					showDropShadow = self.props.showDropShadow,
					fixedListHeight = self.props.fixedListHeight,
					width = x,
					position = UDim2.fromScale(0, 0),
					anchorPoint = Vector2.new(0, y),
					background = self.props.menuListBackground,
					enableTokenOverride = self.props.enableTokenOverride,
					selectionOrder = self.props.selectionOrder,
				}),
			}),
		})
	end)
end

function DropdownMenuList:didMount()
	if self.props.open then
		self:setState({ visible = true })
	end
end

function DropdownMenuList:didUpdate(p, _)
	if self.props.open ~= p.open then
		if self.props.open then
			self:setState({ visible = true })
		else
			self:setState({ visible = false })
		end
	end
end

return DropdownMenuList