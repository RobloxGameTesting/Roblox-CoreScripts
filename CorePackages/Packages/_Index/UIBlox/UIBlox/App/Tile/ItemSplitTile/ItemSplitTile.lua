local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent
local core = parent4.Core
local parent5 = parent4.Parent

local Roact = require(parent5.Roact)
local t = require(parent5.t)
local Foundation = require(parent5.Foundation)
local normalizeFontFace = Foundation.Utility.normalizeFontFace

local withStyle = require(core.Style.withStyle)
local Interactable = require(core.Control.Interactable)
local ControlState = require(core.Control.Enum.ControlState)
local LoadableImage = require(parent4.App.Loading.LoadableImage)
local Images = require(parent3.ImageSet.Images)
local ImageSetComponent = require(core.ImageSet.ImageSetComponent)
local ItemSplitTileFooter = require(parent4.App.Tile.ItemSplitTile.ItemSplitTileFooter)

local udim = UDim.new(0, 8)

local udim_2 = UDim.new(0, 8)
local udim_3 = UDim.new(0, 12)

local ItemSplitTile = Roact.PureComponent:extend("ItemSplitTile")

ItemSplitTile.validateProps = t.strictInterface({
	itemName = t.optional(t.string),

	priceText = t.optional(t.string),

	isOwned = t.optional(t.boolean),

	hasBackground = t.optional(t.boolean),

	isHovered = t.optional(t.boolean),

	onActivated = t.optional(t.callback),

	thumbnail = t.optional(t.string),
})

ItemSplitTile.defaultProps = {
	itemName = "--",
	priceText = "--",
	hasBackground = true,
	isHovered = false,
}

function ItemSplitTile:init()
	self:setState({ controlState = ControlState.Initialize })

	function self.onStateChanged(_, controlState)
		self:setState({ controlState = controlState })
	end
end

function ItemSplitTile:renderImageFrame(image, flag, p, p2)
	local theme = p2.Theme
	local v = p or not flag
	local isTable = typeof(image) == "table"

	return Roact.createElement("Frame", {
		Position = UDim2.fromScale(0, if flag then 0.5 else 0),
		Size = UDim2.fromScale(1, if p then 1 else 0.5),
		ClipsDescendants = true,
		BackgroundTransparency = 1,
	}, {
		Image = if isTable
			then Roact.createElement(ImageSetComponent.Label, {
				BackgroundColor3 = theme.PlaceHolder.Color,
				BackgroundTransparency = 1,
				Image = image,
				Position = UDim2.fromScale(0, if flag then -1 else 0),
				Size = UDim2.fromScale(1, if p then 1 else 2),
			}, {
				UICorner = if v then Roact.createElement("UICorner", { CornerRadius = udim }) else nil,
			})
			else Roact.createElement(LoadableImage, {
				BackgroundColor3 = theme.PlaceHolder.Color,
				BackgroundTransparency = 1,
				Image = image,
				Position = UDim2.fromScale(0.5, if flag then 0 else 1),
				Size = UDim2.fromScale(1, if p then 1 else 2),
				AnchorPoint = Vector2.new(0.5, if p then 1 else 0.5),
				cornerRadius = if v then udim else nil,
				showFailedStateWhenLoadingFailed = true,
				useShimmerAnimationWhileLoading = true,
			}),
	})
end

function ItemSplitTile:renderTopContent(p)
	local hasBackground = self.props.hasBackground
	local isHovered = self.props.isHovered
	local flag = not hasBackground
	local theme = p.Theme
	local image = Images[theme.ItemBackgroundDefault.Image]

	return Roact.createElement("Frame", {
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		SizeConstraint = Enum.SizeConstraint.RelativeXX,
		ZIndex = 2,
	}, {
		BackgroundImage = if self.props.thumbnail
			then Roact.createElement("Frame", {
				Size = UDim2.new(1, 0, 1, 0),
				BackgroundTransparency = 1,
			}, {
				TopImageFrame = self:renderImageFrame(image, false, flag, p),
				BottomImageFrame = if not flag then self:renderImageFrame(image, true, false, p) else nil,
			})
			else nil,

		ItemImage = Roact.createElement("Frame", {
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundTransparency = 1,
		}, {
			TopImageFrame = self:renderImageFrame(self.props.thumbnail, false, flag, p),
			BottomImageFrame = if not flag then self:renderImageFrame(self.props.thumbnail, true, false, p) else nil,
		}),

		HoverShadow = if isHovered and not hasBackground
			then Roact.createElement(ImageSetComponent.Label, {
				ZIndex = 0,
				Position = UDim2.new(0.5, 0, 0.5, 2),
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = 1,
				Size = UDim2.new(1, 0, 1, 12),
				Image = Images["component_assets/dropshadow_24_6"],
				ImageColor3 = theme.DropShadow.Color,
				ImageTransparency = theme.DropShadow.Transparency,
				ScaleType = Enum.ScaleType.Slice,
				SliceCenter = Rect.new(18, 18, 18, 18),
			})
			else nil,
	})
end

function ItemSplitTile:renderBottomContent(p)
	local itemName = self.props.itemName
	local hasBackground = self.props.hasBackground

	local font = p.Font
	local textSize = math.ceil(p.Font.BaseSize * p.Font.Header2.RelativeSize)
	local theme = p.Theme
	local controlState = self.state.controlState

	local udim
	if (self.props.isHovered or controlState == ControlState.Pressed) and hasBackground then
		udim = udim_3
	else
		udim = udim_2
	end

	local yOffset = textSize * 3 + udim_2.Offset + udim.Offset * 2

	local textEmphasis = theme.TextEmphasis

	return Roact.createElement("Frame", {
		Size = UDim2.new(1, 0, 0, yOffset),
		BackgroundTransparency = 1,
		LayoutOrder = 2,
	}, {
		UIListLayout = Roact.createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Vertical,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = udim_2,
		}),
		Padding = Roact.createElement("UIPadding", {
			PaddingLeft = if hasBackground then udim else nil,
			PaddingRight = if hasBackground then udim else nil,
			PaddingTop = if hasBackground then udim else udim_2,
			PaddingBottom = if hasBackground then udim else udim_2,
		}),
		TitleArea = if itemName and string.len(itemName) > 0
			then Roact.createElement("TextLabel", {
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundTransparency = 1,
				Text = itemName,
				FontFace = normalizeFontFace(font.Header2.Font),
				TextSize = textSize,
				TextTransparency = textEmphasis.Transparency,
				TextColor3 = textEmphasis.Color,
				TextWrapped = true,
				TextTruncate = Enum.TextTruncate.AtEnd,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextYAlignment = Enum.TextYAlignment.Top,
				LayoutOrder = 1,
			}, {
				UISizeConstraint = Roact.createElement("UISizeConstraint", {
					MaxSize = Vector2.new(math.huge, textSize * 2),
				}),
			})
			else nil,

		Footer = Roact.createElement(ItemSplitTileFooter, {
			priceText = self.props.priceText,
			isOwned = self.props.isOwned,
			layoutOrder = 2,
		}),
	})
end

function ItemSplitTile:renderTileContent(p)
	local hasBackground = self.props.hasBackground
	local onActivated = self.props.onActivated
	local theme = p.Theme
	local color = if hasBackground then theme.BackgroundUIDefault.Color else nil
	local transparency = if hasBackground then theme.BackgroundUIDefault.Transparency else 1

	return Roact.createElement("Frame", {
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundColor3 = color,
		BackgroundTransparency = transparency,
		ClipsDescendants = true,
		ZIndex = 1,
	}, {
		UICorner = Roact.createElement("UICorner", { CornerRadius = udim }),
		Panel = Roact.createElement("Frame", {
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundTransparency = 1,
		}, {
			UIListLayout = Roact.createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Vertical,
				SortOrder = Enum.SortOrder.LayoutOrder,
			}),
			TopContentPlaceholder = Roact.createElement("Frame", {
				Size = UDim2.new(1, 0, 1, 0),
				SizeConstraint = Enum.SizeConstraint.RelativeXX,
				BackgroundTransparency = 1,
				LayoutOrder = 1,
			}),
			BottomContent = self:renderBottomContent(p),
		}),
		TopContent = self:renderTopContent(p),
		TileOverlay = Roact.createElement(Interactable, {
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundTransparency = 1,
			onStateChanged = self.onStateChanged,
			[Roact.Event.Activated] = onActivated,
			ZIndex = 3,
		}, {
			UICorner = Roact.createElement("UICorner", { CornerRadius = udim }),
			BorderFrame = Roact.createElement("Frame", {
				Size = UDim2.new(1, -2, 1, -2),
				Position = UDim2.fromOffset(1, 1),
				BackgroundTransparency = 1,
				SizeConstraint = if not hasBackground then Enum.SizeConstraint.RelativeXX else nil,
			}, {
				UIStroke = Roact.createElement("UIStroke", {
					Color = theme.Divider.Color,
					Transparency = theme.Divider.Transparency,
					Thickness = 1,
				}),
				UICorner = Roact.createElement("UICorner", { CornerRadius = udim }),
			}),
		}),
	})
end

function ItemSplitTile:render()
	local hasBackground = self.props.hasBackground
	local isHovered = self.props.isHovered

	return withStyle(function(p)
		local theme = p.Theme

		return Roact.createElement("Frame", {
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundTransparency = 1,
		}, {
			UISizeConstraint = Roact.createElement("UISizeConstraint", {
				MinSize = Vector2.new(146, 233),
			}),
			TileContent = self:renderTileContent(p),
			HoverShadow = if isHovered and hasBackground
				then Roact.createElement(ImageSetComponent.Label, {
					ZIndex = 0,
					Position = UDim2.new(0.5, 0, 0.5, 2),
					AnchorPoint = Vector2.new(0.5, 0.5),
					BackgroundTransparency = 1,
					Size = UDim2.new(1, 10, 1, 12),
					Image = Images["component_assets/dropshadow_24_6"],
					ImageColor3 = theme.DropShadow.Color,
					ImageTransparency = theme.DropShadow.Transparency,
					ScaleType = Enum.ScaleType.Slice,
					SliceCenter = Rect.new(18, 18, 18, 18),
				})
				else nil,
		})
	end)
end

return ItemSplitTile