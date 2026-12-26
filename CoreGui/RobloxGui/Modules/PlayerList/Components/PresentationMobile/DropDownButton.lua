local CorePackages = game:GetService("CorePackages")

local Cryo = require(CorePackages.Packages.Cryo)
local Roact = require(CorePackages.Packages.Roact)
local RoactRodux = require(CorePackages.Packages.RoactRodux)
local t = require(CorePackages.Packages.t)
local UIBlox = require(CorePackages.Packages.UIBlox)
local PlayerList = require(CorePackages.Workspace.Packages.PlayerList)

local Foundation = require(CorePackages.Packages.Foundation)
local IconName = Foundation.Enums.IconName
local IconVariant = Foundation.Enums.IconVariant
local IconSize = Foundation.Enums.IconSize
local normalizeFontFace = Foundation.Utility.normalizeFontFace

local useLayoutValues = PlayerList.Common.useLayoutValues

local withStyle = UIBlox.Style.withStyle

local parent = script.Parent.Parent
local connection = parent.Connection
local LayoutValues = require(connection.LayoutValues)
local WithLayoutValues = LayoutValues.WithLayoutValues

local IconButton = require(parent.PresentationCommon.IconButton)

local Colors = require(CorePackages.Workspace.Packages.Style).Colors

local ImageSetLabel = UIBlox.Core.ImageSet.ImageSetLabel
local Images = UIBlox.App.ImageSet.Images

local function isFoundationIconName(icon): boolean -- 1 equivalent call inferred from this helper
	return IconName[icon] ~= nil
end

local DropDownButton = Roact.PureComponent:extend("DropDownButton")

DropDownButton.validateProps = t.strictInterface({
	contentVisible = t.boolean,
	buttonTransparency = t.any,

	text = t.string,
	layoutOrder = t.optional(t.integer),
	icon = t.union(t.string, t.table),
	lastButton = t.boolean,
	forceShowOptions = t.boolean,
	screenSizeX = t.number,
	screenSizeY = t.number,

	onActivated = t.optional(t.callback),
	onDecline = t.optional(t.callback),
	onDismiss = t.optional(t.callback),
	animatingAccept = t.optional(t.boolean),
	animatingDecline = t.optional(t.boolean),
	animatingPercentage = t.optional(t.number),

	layoutValues = t.optional(t.table),
})

function DropDownButton:init()
	self.state = {
		isHovered = false,
		isPressed = false,
		sizeX = 100,
		absolutePosX = 0,
		absolutePosY = 0,
	}
end

function DropDownButton:getColorBackgroundAnimation(data)
	if self.props.animatingPercentage == nil then
		return 0, 0
	end

	local v = self.state.sizeX - data.DropDownRightOptionSize
	local dropDownRightOptionSize = data.DropDownRightOptionSize
	if self.props.animatingDecline then
		v -= data.DropDownRightOptionSize
	end

	local difference = self.state.sizeX - data.DropDownRightOptionSize
	dropDownRightOptionSize += difference * self.props.animatingPercentage
	v -= difference * self.props.animatingPercentage * 0.5

	if v + dropDownRightOptionSize > self.state.sizeX then
		v -= v + dropDownRightOptionSize - self.state.sizeX
	end
	return v, dropDownRightOptionSize
end

function DropDownButton:render()
	return WithLayoutValues(function(data)
		return withStyle(function(p)
			data = self.props.layoutValues

			local v = {
				Transparency = 1,
				Color = Color3.new(1, 1, 1),
			}
			if self.state.isPressed then
				v = p.Theme.BackgroundOnPress
			elseif self.state.isHovered then
				v = p.Theme.BackgroundOnHover
			end

			local image = ""
			if self.props.lastButton then
				image = "rbxasset://textures/ui/BottomRoundedRect8px.png"
			end

			local hasOnActivated = self.props.onActivated ~= nil or self.props.animatingAccept
			local hasOnDecline = self.props.onDecline ~= nil or self.props.animatingDecline
			local visible = self.props.onDecline ~= nil
				or self.props.animatingPercentage ~= nil
				or self.props.forceShowOptions

			local colorBackgroundAnimation, xOffset = self:getColorBackgroundAnimation(data)
			local color = Colors.Green
			if self.props.animatingDecline then
				color = Colors.Red
			elseif self.props.forceShowOptions then
				color = Colors.White
			end

			local v2 = data.DropDownPadding * 2 + data.DropDownIconSize
			local xOffset2 = data.DropDownRightOptionSize * 2
			if visible then
				v2 += xOffset2
			end

			local icon = self.props.icon

			local icon2
			if isFoundationIconName(icon) then -- inferred equivalent call
				icon2 = Roact.createElement("Frame", {
					LayoutOrder = 1,
					Size = UDim2.new(0, data.DropDownIconSize, 0, data.DropDownIconSize),
					BackgroundTransparency = 1,
				}, {
					Icon = Roact.createElement(Foundation.Icon, {
						name = IconName[icon],
						variant = IconVariant.Regular,
						size = IconSize.Large,
						style = {
							Color3 = p.Theme.IconEmphasis.Color,
							Transparency = p.Theme.IconEmphasis.Transparency,
						},
						AnchorPoint = Vector2.new(0.5, 0.5),
						Position = UDim2.new(0.5, 0, 0.5, 0),
					}),
				})
			else
				icon2 = Roact.createElement(ImageSetLabel, {
					LayoutOrder = 1,
					Size = UDim2.new(0, data.DropDownIconSize, 0, data.DropDownIconSize),
					ImageColor3 = p.Theme.IconEmphasis.Color,
					Image = self.props.icon,
					BackgroundTransparency = 1,
				})
			end

			local function onMouseButton1Down()
				if not visible then
					self:setState({ isPressed = true })
				end
			end

			local function onMouseButton1Up()
				self:setState({ isPressed = false })
			end

			return Roact.createElement("ImageButton", {
				LayoutOrder = self.props.layoutOrder,
				Image = image,
				ScaleType = Enum.ScaleType.Slice,
				SliceCenter = Rect.new(8, 8, 24, 16),
				SliceScale = 0.5,
				ImageTransparency = self.props.lastButton and self.props.buttonTransparency or 1,
				ImageColor3 = Color3.fromRGB(0, 0, 0),

				Size = UDim2.new(1, 0, 0, data.DropDownButtonSizeY),
				BackgroundTransparency = if self.props.lastButton then 1 else self.props.buttonTransparency,
				BackgroundColor3 = Color3.fromRGB(0, 0, 0),
				AutoButtonColor = false,
				BorderSizePixel = 0,
				Selectable = not visible,

				[Roact.Event.Activated] = not visible and self.props.onActivated or nil,

				[Roact.Event.MouseEnter] = function()
					if not visible then
						self:setState({ isHovered = true })
					end
				end,

				[Roact.Event.MouseLeave] = function()
					self:setState({ isHovered = false, isPressed = false })
				end,

				[Roact.Change.AbsoluteSize] = function(guiObject)
					self:setState({ sizeX = guiObject.AbsoluteSize.X })
				end,

				[Roact.Change.AbsolutePosition] = function(guiObject)
					self:setState({
						absolutePosX = guiObject.AbsolutePosition.X,
						absolutePosY = guiObject.AbsolutePosition.Y,
					})
				end,

				[Roact.Event.MouseButton1Down] = onMouseButton1Down,
				[Roact.Event.MouseButton1Up] = onMouseButton1Up,
			}, {
				ColorBackground = Roact.createElement("ImageLabel", {
					Visible = self.props.animatingPercentage ~= nil and self.props.contentVisible,
					ZIndex = 1,
					Size = UDim2.new(0, xOffset, 1, 0),
					Position = UDim2.fromOffset(colorBackgroundAnimation, 0),

					Image = image,
					ScaleType = Enum.ScaleType.Slice,
					SliceCenter = Rect.new(8, 8, 24, 16),
					SliceScale = 0.5,
					ImageTransparency = self.props.lastButton and data.IconButtonBackgroundTransparency or 1,
					ImageColor3 = color,
					BackgroundTransparency = if self.props.lastButton then 1 else data.IconButtonBackgroundTransparency,
					BackgroundColor3 = color,
					BorderSizePixel = 0,
				}),

				HoverBackground = Roact.createElement("ImageLabel", {
					ZIndex = 2,
					Size = UDim2.fromScale(1, 1),

					Visible = self.props.contentVisible,

					Image = image,
					ScaleType = Enum.ScaleType.Slice,
					SliceCenter = Rect.new(8, 8, 24, 16),
					SliceScale = 0.5,
					ImageTransparency = self.props.lastButton and v.Transparency or 1,
					ImageColor3 = v.Color,

					BackgroundTransparency = if self.props.lastButton then 1 else v.Transparency,
					BackgroundColor3 = v.Color,
					BorderSizePixel = 0,
				}, {
					InitalPadding = Roact.createElement("UIPadding", {
						PaddingLeft = UDim.new(0, data.DropDownPadding),
					}),

					ListLayout = Roact.createElement("UIListLayout", {
						SortOrder = Enum.SortOrder.LayoutOrder,
						FillDirection = Enum.FillDirection.Horizontal,
						VerticalAlignment = Enum.VerticalAlignment.Center,
						Padding = UDim.new(0, data.DropDownPadding),
					}),

					Icon = icon2,
					Text = Roact.createElement("TextLabel", {
						LayoutOrder = 2,
						Size = UDim2.new(1, -v2, 1, 0),
						Text = self.props.text,
						FontFace = normalizeFontFace(p.Tokens.Typography.TitleLarge.Font),
						TextSize = data.DropDownButtonTextSize,
						TextColor3 = p.Theme.TextEmphasis.Color,
						TextTransparency = p.Theme.TextEmphasis.Transparency,
						TextXAlignment = Enum.TextXAlignment.Left,
						TextTruncate = Enum.TextTruncate.AtEnd,
						BackgroundTransparency = 1,
					}),

					ButtonContainer = Roact.createElement("Frame", {
						LayoutOrder = 3,
						Visible = visible,
						BackgroundTransparency = 1,
						Size = UDim2.new(0, xOffset2, 1, 0),
					}, {
						ConfirmButton = hasOnActivated and Roact.createElement(IconButton, {
							size = UDim2.fromScale(0.5, 1),
							position = UDim2.fromScale(0.5, 0),
							backgroundColor = self.props.onDecline and Colors.Green or Colors.White,
							icon = Images["icons/actions/accept"],
							showBackground = self.props.animatingPercentage == nil,
							onActivated = self.props.onActivated,
						}) or nil,

						DeclineButton = hasOnDecline and Roact.createElement(IconButton, {
							size = UDim2.fromScale(0.5, 1),
							position = UDim2.new(0, 0, 0, 0),
							backgroundColor = Colors.Red,
							icon = Images["icons/actions/reject"],
							showBackground = self.props.animatingPercentage == nil,
							onActivated = self.props.onDecline,
						}) or nil,
					}),
				}),

				DismissInputHandler = Roact.createElement("ImageButton", {
					Image = "",
					BackgroundTransparency = 1,
					Size = UDim2.fromOffset(self.props.screenSizeX, self.props.screenSizeY),
					Position = UDim2.fromOffset(-self.state.absolutePosX, -self.state.absolutePosY),
					Visible = self.props.onDismiss ~= nil and self.props.contentVisible,

					[Roact.Event.Activated] = self.props.onDismiss,
				}),

				Divider = not self.props.lastButton and Roact.createElement("Frame", {
					Visible = self.props.contentVisible,
					ZIndex = 3,
					Size = UDim2.new(1, 0, 0, 1),
					Position = UDim2.fromScale(0, 1),
					AnchorPoint = Vector2.new(0, 1),
					BackgroundTransparency = p.Theme.Divider.Transparency,
					BackgroundColor3 = p.Theme.Divider.Color,
					BorderSizePixel = 0,
				}),
			})
		end)
	end)
end

local function fn(p)
	local layoutValues = useLayoutValues()

	return Roact.createElement(DropDownButton, Cryo.Dictionary.join(p, {
		layoutValues = layoutValues,
	}))
end

local function mapStateToProps(props)
	return {
		screenSizeX = props.screenSize.X,
		screenSizeY = props.screenSize.Y,
	}
end

return RoactRodux.connect(mapStateToProps, nil)(fn)