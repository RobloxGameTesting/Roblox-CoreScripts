local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent

local parent5 = parent4.Parent
local Roact = require(parent5.Roact)
local t = require(parent5.t)
local FitFrame = require(parent5.FitFrame)
local Foundation = require(parent5.Foundation)
local FitFrameVertical = FitFrame.FitFrameVertical

local Label = require(parent4.Core.ImageSet.ImageSetComponent).Label
local GenericTextLabel = require(parent4.Core.Text.GenericTextLabel.GenericTextLabel)
local withStyle = require(parent4.Core.Style.withStyle)
local ButtonType = require(parent4.App.Button.Enum.ButtonType)
local getIconSize = require(parent3.ImageSet.getIconSize)
local IconSize = require(parent3.ImageSet.Enum.IconSize)

local Checkbox = Foundation.Checkbox

local PartialPageModal = require(parent.PartialPageModal)

local EducationalModal = Roact.PureComponent:extend("EducationalModal")

EducationalModal.validateProps = t.strictInterface({
	bodyContents = t.array(t.strictInterface({
		icon = t.optional(t.union(t.string, t.table)),
		text = t.string,
		layoutOrder = t.optional(t.integer),

		isSystemMenuIcon = t.optional(t.boolean),
	})),

	hasDoNotShow = t.optional(t.boolean),

	cancelText = t.string,

	confirmText = t.string,

	doNotShowText = t.optional(t.string),

	titleText = t.optional(t.string),

	titleBackgroundImageProps = t.strictInterface({
		image = t.string,

		imageHeight = t.number,

		text = t.optional(t.string),
	}),

	screenSize = t.Vector2,

	onDismiss = t.callback,

	onCancel = t.callback,

	onConfirm = t.callback,
})

local function ContentItem(props)
	local vector2 = Vector2.new(16, 16)

	local isSystemMenuIcon = props.isSystemMenuIcon or false
	local v = isSystemMenuIcon or props.icon

	local stylePalette = props.stylePalette
	local theme = stylePalette.Theme
	local font = stylePalette.Font
	local textSize = font.Body.RelativeSize * font.BaseSize

	return Roact.createElement("Frame", {
		Size = v and UDim2.new(0, 253, 0, vector2.Y) or UDim2.new(1, 0, 0, vector2.Y),
		AutomaticSize = v and Enum.AutomaticSize.None or Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		LayoutOrder = props.layoutOrder,
	}, {
		HorizontalLayout = Roact.createElement("UIListLayout", {
			SortOrder = Enum.SortOrder.LayoutOrder,
			FillDirection = Enum.FillDirection.Horizontal,
			Padding = isSystemMenuIcon and UDim.new(0, 10) or UDim.new(0, 8),
			VerticalAlignment = Enum.VerticalAlignment.Center,
		}),
		Padding = Roact.createElement("UIPadding", {
			PaddingLeft = isSystemMenuIcon and UDim.new(0, 2) or UDim.new(0, 0),
		}),
		Icon = isSystemMenuIcon and Roact.createElement(Label, {
			BackgroundTransparency = 1,
			Size = UDim2.fromOffset(32, 32),
			Image = "rbxasset://textures/ui/TopBar/iconBase.png",
			LayoutOrder = 1,
		}, {
			Icon = Roact.createElement(Label, {
				ZIndex = 1,
				BackgroundTransparency = 1,
				Position = UDim2.fromScale(0.5, 0.5),
				AnchorPoint = Vector2.new(0.5, 0.5),
				Size = UDim2.fromOffset(24, 24),
				Image = "rbxasset://textures/ui/TopBar/coloredlogo.png",
			}),
		}) or v and Roact.createElement(Label, {
			Image = props.icon,
			Size = UDim2.fromOffset(getIconSize(IconSize.Medium), getIconSize(IconSize.Medium)),
			ImageColor3 = theme.IconDefault.Color,
			ImageTransparency = theme.IconDefault.Transparency,
			BackgroundTransparency = 1,
			LayoutOrder = 1,
		}) or nil,
		Text = props.text and Roact.createElement(GenericTextLabel, {
			Size = UDim2.new(1, 0, 0, vector2.Y),
			AutomaticSize = v and Enum.AutomaticSize.None or Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			Text = props.text,
			TextSize = textSize,
			colorStyle = theme.TextDefault,
			TextTransparency = theme.TextDefault.Transparency,
			fontStyle = font.Body,
			TextXAlignment = v and Enum.TextXAlignment.Left or Enum.TextXAlignment.Center,
			TextWrapped = true,
			LayoutOrder = 2,
		}),
	})
end

function EducationalModal:init()
	self.state = { shouldNotShowAgain = false }
	self.contentSize, self.changeContentSize = Roact.createBinding(Vector2.new(0, 0))

	function self.toggleDoNotShow()
		self:setState(function(p)
			return {
				shouldNotShowAgain = not p.shouldNotShowAgain,
			}
		end)
	end

	function self.onDismiss()
		self.props.onDismiss(self.state.shouldNotShowAgain)
	end
	function self.onCancel()
		self.props.onCancel(self.state.shouldNotShowAgain)
	end
	function self.onConfirm()
		self.props.onConfirm(self.state.shouldNotShowAgain)
	end
end

function EducationalModal:render()
	local props = self.props
	local hasDoNotShow = props.hasDoNotShow

	return withStyle(function(stylePalette)
		local count = 0
		local elements = {}
		for layoutOrder, bodyContent in ipairs(props.bodyContents) do
			local element = Roact.createElement(ContentItem, {
				key = tostring(layoutOrder),
				icon = bodyContent.icon,
				text = bodyContent.text,
				layoutOrder = layoutOrder,
				isSystemMenuIcon = bodyContent.isSystemMenuIcon,
				stylePalette = stylePalette,
			})
			table.insert(elements, element)
			count += 1
		end
		local theme = stylePalette.Theme

		if hasDoNotShow then
			local element = Roact.createElement("Frame", {
				Size = UDim2.new(1, 0, 0, 50),
				LayoutOrder = count + 1,
				BackgroundTransparency = 1,
			}, {
				UIListLayout = Roact.createElement("UIListLayout", {
					SortOrder = Enum.SortOrder.LayoutOrder,
					FillDirection = Enum.FillDirection.Vertical,
					Padding = UDim.new(0, 21),
					VerticalAlignment = Enum.VerticalAlignment.Center,
					HorizontalAlignment = Enum.HorizontalAlignment.Center,
				}),
				Divider = Roact.createElement("Frame", {
					LayoutOrder = 1,
					BackgroundColor3 = theme.Divider.Color,
					BackgroundTransparency = theme.Divider.Transparency,
					BorderSizePixel = 0,
					Size = UDim2.new(1, 0, 0, 1),
				}),
				DoNotShowCheckbox = Roact.createElement(Checkbox, {
					label = props.doNotShowText,
					onActivated = self.toggleDoNotShow,
					isChecked = self.state.shouldNotShowAgain,
					LayoutOrder = 2,
				}),
			})
			table.insert(elements, element)
		end

		return Roact.createElement(PartialPageModal, {
			title = props.titleText,
			titleBackgroundImageProps = props.titleBackgroundImageProps,
			screenSize = props.screenSize,
			bottomPadding = 50,
			buttonStackProps = {
				buttons = {
					{
						props = {
							isDisabled = false,
							onActivated = if hasDoNotShow then self.onCancel else props.onCancel,
							text = props.cancelText,
						},
					},
					{
						buttonType = ButtonType.PrimarySystem,
						props = {
							isDisabled = false,
							onActivated = if hasDoNotShow then self.onConfirm else props.onConfirm,
							text = props.confirmText,
						},
					},
				},
			},
			onCloseClicked = if hasDoNotShow then self.onDismiss else props.onDismiss,
		}, {
			BodyContents = Roact.createElement(FitFrameVertical, {
				BackgroundTransparency = 1,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				width = UDim.new(1, 0),
				contentPadding = UDim.new(0, 28),
				margin = {
					top = 36,
					bottom = 36,
				},
				[Roact.Change.AbsoluteSize] = function(guiObject)
					self.changeContentSize(guiObject.AbsoluteSize)
				end,
			}, elements),
		})
	end)
end

return EducationalModal