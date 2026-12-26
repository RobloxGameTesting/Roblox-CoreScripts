local CorePackages = game:GetService("CorePackages")
local Roact = require(CorePackages.Packages.Roact)
local RoactRodux = require(CorePackages.Packages.RoactRodux)
local t = require(CorePackages.Packages.t)
local UIBlox = require(CorePackages.Packages.UIBlox)

local Foundation = require(CorePackages.Packages.Foundation)
local IconName = Foundation.Enums.IconName
local IconVariant = Foundation.Enums.IconVariant
local IconSize = Foundation.Enums.IconSize
local normalizeFontFace = Foundation.Utility.normalizeFontFace

local withFoundationOrUIBloxStyle = require(CorePackages.Workspace.Packages.CoreGuiCommon).withFoundationOrUIBloxStyle

local SharedFlags = require(CorePackages.Workspace.Packages.SharedFlags)
local FFlagCoreUiMigrateUIBloxToFoundation = SharedFlags.FFlagCoreUiMigrateUIBloxToFoundation

local parent = script.Parent.Parent
local connection = parent.Connection
local LayoutValues = require(connection.LayoutValues)
local WithLayoutValues = LayoutValues.WithLayoutValues

local IconButton = require(parent.PresentationCommon.IconButton)

local Colors = require(CorePackages.Workspace.Packages.Style).Colors

local ImageSetLabel = UIBlox.Core.ImageSet.ImageSetLabel
local Images = UIBlox.App.ImageSet.Images
local Enabled = require(CorePackages.Workspace.Packages.Chrome).Enabled

local function isFoundationIconName(icon): boolean -- 2 equivalent calls inferred from this helper
	return IconName[icon] ~= nil
end

local DropDownButton = Roact.PureComponent:extend("DropDownButton")

DropDownButton.validateProps = t.strictInterface({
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
		return withFoundationOrUIBloxStyle(function(tokens, p)
			return {
				Tokens = tokens,
				Theme = {
					BackgroundContrast = {
						Color = tokens.Color.Surface.Surface_100.Color3,
						Transparency = tokens.Color.Surface.Surface_100.Transparency,
					},
					BackgroundOnHover = {
						Color = tokens.Color.State.Hover.Color3,
						Transparency = tokens.Color.State.Hover.Transparency,
					},
					BackgroundOnPress = {
						Color = tokens.Color.State.Press.Color3,
						Transparency = tokens.Color.State.Press.Transparency,
					},
					BackgroundUIContrast = {
						Color = tokens.Color.OverMedia.OverMedia_0.Color3,
						Transparency = tokens.Color.OverMedia.OverMedia_0.Transparency,
					},
					Divider = {
						Color = tokens.Color.Stroke.Emphasis.Color3,
						Transparency = tokens.Color.Stroke.Emphasis.Transparency,
					},
					IconEmphasis = {
						Color = tokens.Color.Content.Emphasis.Color3,
						Transparency = tokens.Color.Content.Emphasis.Transparency,
					},
					TextEmphasis = {
						Color = tokens.Color.Content.Emphasis.Color3,
						Transparency = tokens.Color.Content.Emphasis.Transparency,
					},
				},
				Font = {
					BaseSize = 1,
					Header2 = {
						Font = tokens.Typography.TitleLarge.Font,
						RelativeSize = tokens.Typography.TitleLarge.FontSize,
					},
				},
				Settings = { PreferredTransparency = p.preferredTransparency },
			}
		end, function(props)
			local color
			if Enabled() then
				color = props.Theme.BackgroundUIContrast.Color
			else
				color = props.Theme.BackgroundContrast.Color
			end

			local v = {
				Color = color,
				Transparency = data.OverrideBackgroundTransparency * props.Settings.PreferredTransparency,
			}
			local v2 = {
				Transparency = 1,
				Color = Color3.new(1, 1, 1),
			}
			if self.state.isPressed then
				v2 = props.Theme.BackgroundOnPress
			elseif self.state.isHovered then
				v2 = props.Theme.BackgroundOnHover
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
			local color2 = Colors.Green
			if self.props.animatingDecline then
				color2 = Colors.Red
			elseif self.props.forceShowOptions then
				color2 = Colors.White
			end

			local v3 = data.DropDownPadding * 2 + data.DropDownIconSize
			local xOffset2 = data.DropDownRightOptionSize * 2
			if visible then
				v3 += xOffset2
			end

			local function onMouseButton1Down()
				if not visible then
					self:setState({ isPressed = true })
				end
			end

			local function onMouseButton1Up()
				self:setState({ isPressed = false })
			end

			local icon
			local propsIcon = self.props.icon
			if isFoundationIconName(propsIcon) or FFlagCoreUiMigrateUIBloxToFoundation then -- inferred equivalent call
				local name
				local size
				if isFoundationIconName(propsIcon) then -- inferred equivalent call
					name = IconName[propsIcon]
					size = IconSize.Large
				elseif FFlagCoreUiMigrateUIBloxToFoundation then
					name = if typeof(propsIcon) == "string" then propsIcon else nil
					size = IconSize.Medium
				end

				if name then
					icon = Roact.createElement("Frame", {
						LayoutOrder = 1,
						Size = UDim2.new(0, data.DropDownIconSize, 0, data.DropDownIconSize),
						BackgroundTransparency = 1,
					}, {
						Icon = Roact.createElement(Foundation.Icon, {
							name = name,
							variant = IconVariant.Regular,
							size = size,
							style = {
								Color3 = props.Theme.IconEmphasis.Color,
								Transparency = props.Theme.IconEmphasis.Transparency,
							},
							AnchorPoint = Vector2.new(0.5, 0.5),
							Position = UDim2.new(0.5, 0, 0.5, 0),
						}),
					})
				else
					icon = Roact.createElement(Foundation.Image, {
						Image = propsIcon.Image,
						imageRect = { offset = propsIcon.ImageRectOffset, size = propsIcon.ImageRectSize },
						Size = UDim2.new(0, data.DropDownIconSize, 0, data.DropDownIconSize),
						imageStyle = {
							Color3 = props.Theme.IconEmphasis.Color,
							Transparency = props.Theme.IconEmphasis.Transparency,
						},
						BackgroundTransparency = 1,
						LayoutOrder = 1,
					})
				end
			else
				icon = Roact.createElement(ImageSetLabel, {
					LayoutOrder = 1,
					Size = UDim2.new(0, data.DropDownIconSize, 0, data.DropDownIconSize),
					ImageColor3 = props.Theme.IconEmphasis.Color,
					Image = self.props.icon,
					BackgroundTransparency = 1,
				})
			end

			return Roact.createElement("ImageButton", {
				LayoutOrder = self.props.layoutOrder,
				Image = image,
				ScaleType = Enum.ScaleType.Slice,
				SliceCenter = Rect.new(8, 8, 24, 16),
				SliceScale = 0.5,
				ImageTransparency = self.props.lastButton and v.Transparency or 1,
				ImageColor3 = v.Color,

				Size = UDim2.new(1, 0, 0, data.DropDownButtonSizeY),
				BackgroundTransparency = if self.props.lastButton then 1 else v.Transparency,
				BackgroundColor3 = v.Color,
				AutoButtonColor = false,
				BorderSizePixel = 0,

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
					Visible = self.props.animatingPercentage ~= nil,
					ZIndex = 1,
					Size = UDim2.new(0, xOffset, 1, 0),
					Position = UDim2.new(0, colorBackgroundAnimation, 0, 0),

					Image = image,
					ScaleType = Enum.ScaleType.Slice,
					SliceCenter = Rect.new(8, 8, 24, 16),
					SliceScale = 0.5,
					ImageTransparency = self.props.lastButton and data.IconButtonBackgroundTransparency or 1,
					ImageColor3 = color2,
					BackgroundTransparency = if self.props.lastButton then 1 else data.IconButtonBackgroundTransparency,
					BackgroundColor3 = color2,
					BorderSizePixel = 0,
				}),

				HoverBackground = Roact.createElement("ImageLabel", {
					ZIndex = 2,
					Size = UDim2.new(1, 0, 1, 0),

					Image = image,
					ScaleType = Enum.ScaleType.Slice,
					SliceCenter = Rect.new(8, 8, 24, 16),
					SliceScale = 0.5,
					ImageTransparency = self.props.lastButton and v2.Transparency or 1,
					ImageColor3 = v2.Color,

					BackgroundTransparency = if self.props.lastButton then 1 else v2.Transparency,
					BackgroundColor3 = v2.Color,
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

					Icon = icon,
					Text = Roact.createElement("TextLabel", {
						LayoutOrder = 2,
						Size = UDim2.new(1, -v3, 1, 0),
						Text = self.props.text,
						FontFace = normalizeFontFace(props.Tokens.Typography.TitleLarge.Font),
						TextSize = props.Font.BaseSize * props.Font.Header2.RelativeSize,
						TextColor3 = props.Theme.TextEmphasis.Color,
						TextTransparency = props.Theme.TextEmphasis.Transparency,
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
							size = UDim2.new(0.5, 0, 1, 0),
							position = UDim2.new(0.5, 0, 0, 0),
							backgroundColor = self.props.onDecline and Colors.Green or Colors.White,
							icon = FFlagCoreUiMigrateUIBloxToFoundation and "icons/actions/accept"
								or Images["icons/actions/accept"],
							showBackground = self.props.animatingPercentage == nil,
							onActivated = self.props.onActivated,
						}) or nil,

						DeclineButton = hasOnDecline and Roact.createElement(IconButton, {
							size = UDim2.new(0.5, 0, 1, 0),
							position = UDim2.new(0, 0, 0, 0),
							backgroundColor = Colors.Red,
							icon = FFlagCoreUiMigrateUIBloxToFoundation and "icons/actions/reject"
								or Images["icons/actions/reject"],
							showBackground = self.props.animatingPercentage == nil,
							onActivated = self.props.onDecline,
						}) or nil,
					}),
				}),

				DismissInputHandler = Roact.createElement("ImageButton", {
					Image = "",
					BackgroundTransparency = 1,
					Size = UDim2.new(0, self.props.screenSizeX, 0, self.props.screenSizeY),
					Position = UDim2.new(0, -self.state.absolutePosX, 0, -self.state.absolutePosY),
					Visible = self.props.onDismiss ~= nil,

					[Roact.Event.Activated] = self.props.onDismiss,
				}),

				Divider = not self.props.lastButton and Roact.createElement("Frame", {
					ZIndex = 3,
					Size = UDim2.new(1, 0, 0, 1),
					Position = UDim2.new(0, 0, 1, 0),
					AnchorPoint = Vector2.new(0, 1),
					BackgroundTransparency = props.Theme.Divider.Transparency,
					BackgroundColor3 = props.Theme.Divider.Color,
					BorderSizePixel = 0,
				}),
			})
		end)
	end)
end

local function mapStateToProps(props)
	return {
		screenSizeX = props.screenSize.X,
		screenSizeY = props.screenSize.Y,
	}
end

return RoactRodux.UNSTABLE_connect2(mapStateToProps, nil)(DropDownButton)