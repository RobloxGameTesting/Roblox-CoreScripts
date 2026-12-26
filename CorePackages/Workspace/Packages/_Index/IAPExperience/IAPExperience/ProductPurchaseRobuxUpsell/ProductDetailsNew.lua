local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent

local Roact = require(parent3.Roact)

local RoactFitComponents = require(parent3.RoactFitComponents)
local FitFrameVertical = RoactFitComponents.FitFrameVertical
local FitTextLabel = RoactFitComponents.FitTextLabel

local UIBlox = require(parent3.UIBlox)

local Images = UIBlox.App.ImageSet.Images
local ImageSetLabel = UIBlox.Core.ImageSet.ImageSetLabel
local IconSize = UIBlox.App.Constant.IconSize
local withStyle = UIBlox.Core.Style.withStyle

local ModelViewport = require(parent2.Generic.ModelViewport)
local Constants = require(parent2.Generic.Constants)

local getEnableCondenseRobuxUpsell = require(parent2.Flags.getEnableCondenseRobuxUpsell)

local iconscommonrobux = Images["icons/common/robux"]
local iconsstatusimageunavailable = Images["icons/status/imageunavailable"]

local FFlagPopularFillIconEnabled = require(parent2.Flags.FFlagPopularFillIconEnabled)
local GetFStringPopularFillIconLocation = require(parent2.Flags.GetFStringPopularFillIconLocation)

local image = if FFlagPopularFillIconEnabled then Images[GetFStringPopularFillIconLocation()] else nil

local udim = if FFlagPopularFillIconEnabled then UDim2.new(0, 16, 0, 16) else UDim2.new(0, 0, 0, 0)

local ProductDetailsNew = Roact.Component:extend(script.Name)

function ProductDetailsNew:init()
	self.contentRef = Roact.createRef()
	self.state = { contentSize = Vector2.new(0, 0) }
	function self.changeContentSize(guiObject)
		if self.state.contentSize ~= guiObject.AbsoluteSize then
			self:setState({ contentSize = guiObject.AbsoluteSize })
		end
	end
end

local function getPopularityThreshold(catalogSize: number, userVariant: number): number
	if userVariant ~= 1 and userVariant ~= 2 then
		return 0
	end

	if catalogSize <= 2 then
		return 0
	elseif catalogSize <= 5 then
		return 1
	elseif catalogSize <= 7 then
		return if userVariant == 1 then 1 else 2
	elseif catalogSize <= 9 then
		return if userVariant == 1 then 2 elseif catalogSize <= 8 then 2 else 3
	elseif catalogSize <= 20 then
		return if userVariant == 1 then 2 else 4
	elseif catalogSize <= 50 then
		return if userVariant == 1 then 3 else 5
	elseif catalogSize <= 100 then
		return if userVariant == 1 then 4 else 7
	end
	return if userVariant == 1 then 7 else 12
end

local function createItemBadge(_, props)
	local popularIcon

	if FFlagPopularFillIconEnabled and props.isPopularItem then
		popularIcon = Roact.createElement(ImageSetLabel, {
			Size = udim,
			BackgroundTransparency = 1,
			Image = image,
			ImageColor3 = Color3.fromRGB(0, 0, 0),
			LayoutOrder = 1,
		})
	end

	local children = {
		UIListLayout = Roact.createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Left,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, 1),
		}),
		TextLabel = Roact.createElement("TextLabel", {
			Text = props.badgeText,
			BackgroundTransparency = 1,
			Size = UDim2.new(0, 34, 0, 12),
			AutomaticSize = Enum.AutomaticSize.X,
			TextColor3 = Color3.fromRGB(25, 27, 29),
			Font = Enum.Font.BuilderSansBold,
			TextSize = 12,
			TextYAlignment = Enum.TextYAlignment.Center,
			TextXAlignment = Enum.TextXAlignment.Left,
			LayoutOrder = 2,
		}),
		UIPadding = Roact.createElement("UIPadding", {
			PaddingLeft = UDim.new(0, 4),
			PaddingRight = UDim.new(0, 8),
			PaddingTop = UDim.new(0, 2),
			PaddingBottom = UDim.new(0, 2),
		}),
		UICorner = Roact.createElement("UICorner", { CornerRadius = UDim.new(1, 8) }),
		UIStroke = Roact.createElement("UIStroke", {
			Color = Color3.fromRGB(206, 183, 115),
			Thickness = 1,
		}),
	}

	if popularIcon then
		children.PopularIcon = popularIcon
	end

	return Roact.createElement("Frame", {
		BackgroundTransparency = 0,
		Size = UDim2.new(0, 44, 0, 20),
		BackgroundColor3 = Color3.fromRGB(239, 215, 109),
		AutomaticSize = Enum.AutomaticSize.XY,
		LayoutOrder = 3,
		AnchorPoint = Vector2.new(0, 1),
	}, children)
end

local function createItemIconComponent(image, xOffset, yOffset, theme, _)
	local children = {
		ItemImage = Roact.createElement(ImageSetLabel, {
			BackgroundTransparency = 1,
			Size = UDim2.new(0, xOffset, 0, yOffset),
			ScaleType = Enum.ScaleType.Stretch,
			Image = image,
			ImageTransparency = image == iconsstatusimageunavailable and theme.UIDefault.Transparency or 0,
			ImageColor3 = image == iconsstatusimageunavailable and theme.UIDefault.Color or Color3.new(1, 1, 1),
		}),
	}

	return Roact.createElement(FitFrameVertical, {
		BackgroundTransparency = 1,
		width = UDim.new(1, 0),
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		VerticalAlignment = Enum.VerticalAlignment.Top,
		LayoutOrder = 1,
	}, children)
end

local function createItemDetailsComponent(props, maximumWidth: number, theme, font)
	local children = {
		ItemName = Roact.createElement(FitTextLabel, {
			LayoutOrder = 1,
			BackgroundTransparency = 1,
			width = FitTextLabel.Width.FitToText,
			maximumWidth = maximumWidth * 0.55,
			Font = font.Header2.Font,
			Text = props.itemName,
			TextSize = font.BaseSize * font.Header2.RelativeSize,
			TextColor3 = theme.TextEmphasis.Color,
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Left,
		}),
		ItemCostFrame = Roact.createElement(FitFrameVertical, {
			LayoutOrder = 2,
			BackgroundTransparency = 1,
			width = UDim.new(0.5, 0),
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Left,
			VerticalAlignment = Enum.VerticalAlignment.Top,
			contentPadding = UDim.new(0, 2),
		}, {
			RobuxIcon = Roact.createElement(ImageSetLabel, {
				LayoutOrder = 1,
				BackgroundTransparency = 1,
				Size = UDim2.new(0, 24, 0, 24),
				ScaleType = Enum.ScaleType.Stretch,
				Image = iconscommonrobux,
				ImageColor3 = theme.IconEmphasis.Color,
				ImageTransparency = theme.IconEmphasis.Transparency,
			}),
			ItemCost = Roact.createElement(FitTextLabel, {
				LayoutOrder = 2,
				BackgroundTransparency = 1,
				TextWrapped = true,
				width = FitTextLabel.Width.FitToText,
				maximumWidth = maximumWidth,
				Font = font.Header2.Font,
				Text = tostring(props.itemRobuxCost),
				TextSize = font.BaseSize * font.Header2.RelativeSize,
				TextColor3 = theme.TextEmphasis.Color,
			}),
		}),
	}

	if
		props.userVariant
		and props.catalogSize
		and props.salesRank
		and getPopularityThreshold(props.catalogSize, props.userVariant) >= props.salesRank
	then
		children.ItemBadge = createItemBadge(font, props)
	end

	return Roact.createElement(FitFrameVertical, {
		LayoutOrder = 2,
		BackgroundTransparency = 1,
		width = UDim.new(0.45, 0),
		FillDirection = Enum.FillDirection.Vertical,
		HorizontalAlignment = Enum.HorizontalAlignment.Left,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		contentPadding = UDim.new(0, 5),
	}, children)
end

function ProductDetailsNew:render()
	local props = self.props

	return withStyle(function(p)
		local theme = p.Theme
		local font = p.Font

		local v = Constants.NORMAL_ICON_SIZE
		if props.model == nil and props.itemIcon == nil then
			v = IconSize.Large
		end
		local itemIconWidth = getEnableCondenseRobuxUpsell() and props.itemIconWidth or v

		local itemIconHeight = getEnableCondenseRobuxUpsell() and props.itemIconHeight or v

		local itemIcon
		if props.model ~= nil then
			itemIcon = Roact.createElement(ModelViewport, {
				model = props.model,
				Position = UDim2.fromOffset(5, 5),
				Size = UDim2.fromOffset(itemIconWidth, itemIconHeight),
			})
		else
			itemIcon = createItemIconComponent(
				props.itemIcon or iconsstatusimageunavailable,
				itemIconWidth,
				itemIconHeight,
				theme,
				props
			)
		end

		local itemDetailsComponent = createItemDetailsComponent(props, self.state.contentSize.X, theme, font)

		return Roact.createElement(FitFrameVertical, {
			LayoutOrder = props.layoutOrder,
			BackgroundTransparency = 1,
			width = UDim.new(1, 0),
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			contentPadding = UDim.new(0, 6),

			[Roact.Ref] = self.contentRef,
			[Roact.Change.AbsoluteSize] = self.changeContentSize,
		}, {
			ItemIconFrame = Roact.createElement(FitFrameVertical, {
				LayoutOrder = 1,
				BackgroundTransparency = 1,
				width = UDim.new(0.45, 0),
				HorizontalAlignment = Enum.HorizontalAlignment.Right,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				margin = {
					top = 0,
					bottom = 0,
					left = 0,
					right = 20,
				},
			}, { ItemIcon = itemIcon }),
			ItemDetailsFrame = itemDetailsComponent,
		})
	end)
end

return ProductDetailsNew