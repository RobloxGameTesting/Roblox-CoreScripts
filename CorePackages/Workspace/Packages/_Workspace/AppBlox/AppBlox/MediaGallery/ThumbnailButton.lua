local AppBlox = script:FindFirstAncestor("AppBlox")

local parent = AppBlox.Parent
local Roact = require(parent.Roact)
local t = require(parent.t)

local UIBlox = require(parent.UIBlox)
local Button = UIBlox.App.Button.Button
local ButtonType = UIBlox.App.Button.Enum.ButtonType
local ControlState = UIBlox.Core.Control.Enum.ControlState
local IconSize = UIBlox.App.ImageSet.Enum.IconSize
local Images = UIBlox.App.ImageSet.Images
local ImageSetLabel = UIBlox.Core.ImageSet.ImageSetLabel
local Interactable = UIBlox.Core.Control.Interactable
local LoadableImage = UIBlox.App.Loading.LoadableImage
local getIconSize = UIBlox.App.ImageSet.getIconSize
local withStyle = UIBlox.Core.Style.withStyle

local HoverButtonBackground = require(script.Parent.HoverButtonBackground)

local iconSize = getIconSize(IconSize.Large)

local udim = UDim2.fromScale(0.4, 0.512)
local udim_2 = UDim2.fromOffset(64, 48)
local udim_3 = UDim2.fromScale(0.25, 0.33)

local ThumbnailButton = Roact.Component:extend("ThumbnailButton")

ThumbnailButton.validateProps = t.strictInterface({
	layoutOrder = t.optional(t.number),
	size = t.optional(t.UDim2),
	anchorPoint = t.optional(t.Vector2),
	position = t.optional(t.UDim2),

	itemKey = t.any,
	imageId = t.optional(t.string),
	isVideo = t.optional(t.boolean),
	useScaledPlayButton = t.optional(t.boolean),
	isSelected = t.optional(t.boolean),
	userInteractionEnabled = t.optional(t.boolean),
	onActivated = t.optional(t.callback),
	onPlayActivated = t.optional(t.callback),
})

ThumbnailButton.defaultProps = {
	size = UDim2.fromScale(1, 1),
	imageId = "",
	isVideo = false,
	isSelected = false,
	userInteractionEnabled = true,
}

function ThumbnailButton:init()
	self:setState({ controlState = ControlState.Initialize })

	function self.onStateChanged(_, controlState)
		self:setState({ controlState = controlState })
	end

	function self.onActivated()
		if self.props.onActivated then
			self.props.onActivated(self.props.itemKey)
		end
	end

	function self.onPlayActivated()
		if self.props.onPlayActivated then
			self.props.onPlayActivated(self.props.itemKey)
		end
	end
end

function ThumbnailButton:renderButton()
	local useScaledPlayButton = self.props.useScaledPlayButton
	local size = if useScaledPlayButton then udim else udim_2
	return withStyle(function(p)
		local layoutOrder = self.props.layoutOrder
		local anchorPoint = self.props.anchorPoint
		local position = self.props.position
		local propsSize = self.props.size
		local isSelected = self.props.isSelected
		local imageId = self.props.imageId
		local isVideo = self.props.isVideo
		local userInteractionEnabled = self.props.userInteractionEnabled

		local controlState = self.state.controlState
		local isHover = controlState == ControlState.Hover
		local v = isSelected and p.Theme.BackgroundDefault or p.Theme.BackgroundUIDefault

		return Roact.createElement(Interactable, {
			LayoutOrder = layoutOrder,
			Size = propsSize,
			AnchorPoint = anchorPoint,
			Position = position,
			AutoButtonColor = false,
			BackgroundColor3 = v.Color,
			BackgroundTransparency = v.Transparency,
			onStateChanged = self.onStateChanged,
			userInteractionEnabled = userInteractionEnabled,
			[Roact.Event.Activated] = self.onActivated,
		}, {
			Corner = Roact.createElement("UICorner", { CornerRadius = UDim.new(0, 8) }),
			Tile = Roact.createElement(LoadableImage, {
				Size = UDim2.fromScale(1, 1),
				cornerRadius = UDim.new(0, 8),
				Image = imageId,
				useShimmerAnimationWhileLoading = true,
				ZIndex = -1,
			}),
			PlayButton = if isVideo
				then Roact.createElement(Button, {
					buttonType = ButtonType.PrimaryContextual,
					size = size,
					anchorPoint = Vector2.new(0.5, 0.5),
					position = UDim2.fromScale(0.5, 0.5),
					icon = if useScaledPlayButton then nil else Images["icons/common/play"],
					onActivated = self.onPlayActivated,
				})
				else nil,

			PlayIcon = if isVideo and useScaledPlayButton
				then Roact.createElement(ImageSetLabel, {
					Size = udim_3,
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.fromScale(0.5, 0.5),
					Image = Images["icons/common/play"],
					BackgroundTransparency = 1,
					ZIndex = 2,
				})
				else nil,

			HoverBackground = isHover and Roact.createElement(HoverButtonBackground) or nil,
		})
	end)
end

function ThumbnailButton:renderEmptyState()
	return withStyle(function(p)
		local layoutOrder = self.props.layoutOrder
		local anchorPoint = self.props.anchorPoint
		local position = self.props.position
		local size = self.props.size

		return Roact.createElement("Frame", {
			LayoutOrder = layoutOrder,
			Size = size,
			AnchorPoint = anchorPoint,
			Position = position,
			BackgroundColor3 = p.Theme.BackgroundUIDefault.Color,
			BackgroundTransparency = p.Theme.BackgroundUIDefault.Transparency,
		}, {
			Corner = Roact.createElement("UICorner", { CornerRadius = UDim.new(0, 8) }),
			Icon = Roact.createElement(ImageSetLabel, {
				Size = UDim2.fromOffset(iconSize, iconSize),
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Image = Images["icons/imageUnavailable"],
				ImageColor3 = p.Theme.UIDefault.Color,
				ImageTransparency = p.Theme.UIDefault.Transparency,
				BackgroundTransparency = 1,
			}),
		})
	end)
end

function ThumbnailButton:render()
	if self.props.imageId == "" then
		return self:renderEmptyState()
	end

	return self:renderButton()
end

return ThumbnailButton