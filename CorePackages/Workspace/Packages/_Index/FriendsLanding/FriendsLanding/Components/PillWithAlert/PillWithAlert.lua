local FriendsLanding = script:FindFirstAncestor("FriendsLanding")
local dependencies = require(FriendsLanding.dependencies)

local Roact = dependencies.Roact
local t = dependencies.t
local TextService = dependencies.TextService
local UIBlox = dependencies.UIBlox
local Foundation = dependencies.Foundation
local Radius = Foundation.Enums.Radius
local Skeleton = Foundation.Skeleton

local IconSize = UIBlox.App.ImageSet.Enum.IconSize
local getIconSize = UIBlox.App.ImageSet.getIconSize
local withStyle = UIBlox.Core.Style.withStyle
local validateImage = UIBlox.Core.ImageSet.Validator.validateImage
local ControlState = UIBlox.Core.Control.Enum.ControlState
local Interactable = UIBlox.Core.Control.Interactable
local Badge = UIBlox.App.Indicator.Badge
local BadgeStates = UIBlox.App.Indicator.Enum.BadgeStates

local StyledTextLabel = UIBlox.App.Text.StyledTextLabel
local ImageSetLabel = UIBlox.Core.ImageSet.ImageSetLabel

local function fn(keys, controlState, p)
	local key = keys[controlState] or keys[ControlState.Default]

	local state = {
		Color = p.Theme[key].Color,
		Transparency = p.Theme[key].Transparency,
	}

	if controlState == ControlState.Disabled or controlState == ControlState.Pressed then
		state.Transparency = 0.5 * state.Transparency + 0.5
	end

	return state
end

local PillWithAlert = Roact.PureComponent:extend("Pill")

PillWithAlert.validateProps = t.strictInterface({
	text = t.optional(t.string),
	isSelected = t.optional(t.boolean),
	isDisabled = t.optional(t.boolean),
	isLoading = t.optional(t.boolean),
	icon = t.union(t.string, validateImage),

	onActivated = t.callback,
})

function PillWithAlert:init()
	self.state = { controlState = ControlState.Initialize }

	function self.onStateChanged(_, controlState)
		self:setState({ controlState = controlState })
	end
end

function PillWithAlert:render()
	return withStyle(function(p)
		local font = p.Font

		local isSelected = self.props.isSelected
		local isDisabled = self.props.isDisabled
		local isLoading = self.props.isLoading
		local icon = self.props.icon
		local text = self.props.text
		local onActivated = self.props.onActivated

		local v = {
			[ControlState.Default] = isSelected and "SystemPrimaryContent" or "IconDefault",
			[ControlState.Hover] = isSelected and "SystemPrimaryContent" or "IconEmphasis",
		}
		local v2 = {
			[ControlState.Default] = isSelected and "SystemPrimaryContent" or "TextDefault",
			[ControlState.Hover] = isSelected and "SystemPrimaryContent" or "TextEmphasis",
		}
		local v3 = {
			[ControlState.Default] = isSelected and "SystemPrimaryDefault" or "BackgroundUIDefault",
			[ControlState.Hover] = isSelected and "SystemPrimaryOnHover" or "BackgroundUIDefault",
		}

		local state = fn(v, self.state.controlState, p)
		local colorStyle = fn(v2, self.state.controlState, p)
		local state2 = fn(v3, self.state.controlState, p)

		local iconSize = getIconSize(IconSize.Small)
		local product = font.CaptionHeader.RelativeSize * font.BaseSize
		local x = TextService:GetTextSize(text, product, font.CaptionHeader.Font, Vector2.new(10000, 10000)).X

		local v4 = x + 24
		local x2 = 240 - (32 + iconSize + 12)
		if isLoading then
			return nil
		end
		return Roact.createElement(Interactable, {
			Size = UDim2.new(0, v4 + 8 + iconSize + 12, 0, 28),
			BackgroundColor3 = state2.Color,
			BackgroundTransparency = state2.Transparency,
			AutoButtonColor = false,
			BorderSizePixel = 0,
			LayoutOrder = 1,
			isDisabled = isDisabled,
			[Roact.Event.Activated] = not isLoading and onActivated or nil,
			onStateChanged = self.onStateChanged,
		}, {
			UIListLayout = Roact.createElement("UIListLayout", {
				Padding = UDim.new(0, 0),
				FillDirection = Enum.FillDirection.Horizontal,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
			}),
			Content = Roact.createElement("Frame", {
				Size = UDim2.new(0, x + 8 + iconSize + 12, 1, 0),
				ClipsDescendants = true,
				BackgroundTransparency = 1,
			}, {
				UIListLayout = Roact.createElement("UIListLayout", {
					Padding = UDim.new(0, 4),
					SortOrder = Enum.SortOrder.LayoutOrder,
					FillDirection = Enum.FillDirection.Horizontal,
					VerticalAlignment = Enum.VerticalAlignment.Center,
					HorizontalAlignment = Enum.HorizontalAlignment.Center,
				}),
				Icon = Roact.createElement(ImageSetLabel, {
					AnchorPoint = Vector2.new(0.5, 0.5),
					Size = UDim2.fromOffset(iconSize, iconSize),
					BackgroundTransparency = 1,
					LayoutOrder = 2,
					Image = icon,
					ImageColor3 = state.Color,
					ImageTransparency = state.Transparency,
				}),
				TextArea = string.len(text) > 0 and Roact.createElement("Frame", {
					Size = UDim2.fromOffset(x, product),
					LayoutOrder = 3,
					BackgroundTransparency = 1,
				}, {
					PillText = Roact.createElement(StyledTextLabel, {
						text = text,
						fontStyle = font.CaptionHeader,
						colorStyle = colorStyle,
						textTruncate = Enum.TextTruncate.AtEnd,
						textXAlignment = Enum.TextXAlignment.Left,
						textYAlignment = Enum.TextYAlignment.Center,
						size = UDim2.fromOffset(x2, product),
						[Roact.Ref] = self.PillText,
					}),
					Roact.createElement("UISizeConstraint", { MaxSize = Vector2.new(x2, 28) }),
				}),
				BadgeFrame = Roact.createElement("Frame", {
					Size = UDim2.fromOffset(12, 12),
					LayoutOrder = 4,
					BackgroundTransparency = 1,
				}, {
					Badge = Roact.createElement(Badge, { value = BadgeStates.isEmpty }),
				}),
				UISizeConstraint = Roact.createElement("UISizeConstraint", {
					MaxSize = Vector2.new(216, 28),
				}),
			}),
			UICorner = Roact.createElement("UICorner", { CornerRadius = UDim.new(1, 0) }),
			UISizeConstraint = Roact.createElement("UISizeConstraint", {
				MaxSize = Vector2.new(240, 28),
			}),
		}) or Roact.createElement(Skeleton, {
			Size = UDim2.new(0, v4 + 4 + iconSize, 0, 28),
			radius = Radius.Circle,
		})
	end)
end

return PillWithAlert