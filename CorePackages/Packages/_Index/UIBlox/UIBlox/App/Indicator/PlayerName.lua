local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent

local React = require(parent4.React)
local Cryo = require(parent4.Cryo)
local Foundation = require(parent4.Foundation)
local normalizeFontFace = Foundation.Utility.normalizeFontFace

local ImagesTypes = require(parent2.ImageSet.ImagesTypes)
local StyleTypes = require(parent2.Style.StyleTypes)

local Label = require(parent3.Core.ImageSet.ImageSetComponent).Label
local Skeleton = Foundation.Skeleton

local useStyle = require(parent3.Core.Style.useStyle)

local UIBloxConfig = require(parent3.UIBloxConfig)
local OpenTypeSupport = require(parent3.Utility.OpenTypeSupport)

local function getStyleDefaults(tokens) -- 2 equivalent calls inferred from this helper
	return {
		iconLabelSpacing = tokens.Size.Size_50,
		iconSize = tokens.Size.Size_400,
		iconColorStyle = tokens.Color.Content.Default,
		labelTypography = tokens.Typography.CaptionMedium,
		labelColorStyle = tokens.Color.Content.Default,
	}
end

local function getDisplayNameStyleDefaults(tokens) -- 1 equivalent call inferred from this helper
	return {
		iconLabelSpacing = tokens.Size.Size_50,
		iconSize = tokens.Size.Size_400,
		labelTypography = tokens.Typography.TitleLarge,
		labelColorStyle = tokens.Color.Content.Emphasis,
	}
end

local function getUserNameStyleDefaults(tokens) -- 1 equivalent call inferred from this helper
	return {
		iconLabelSpacing = tokens.Size.Size_50,
		iconSize = tokens.Size.Size_300,
		iconColorStyle = tokens.Color.Content.Default,
		labelTypography = tokens.Typography.CaptionMedium,
		labelColorStyle = tokens.Color.Content.Default,
	}
end

local function NameItem(props)
	local layoutOrder = props.layoutOrder
	local isReversed = props.isReversed
	local itemProps = props.itemProps
	local itemStyleDefaults = props.itemStyleDefaults

	local icon = itemProps.icon
	local labelText = itemProps.labelText
	local useTextAsIcon = itemProps.useTextAsIcon
	local onActivated = itemProps.onActivated
	local isLoading = itemProps.isLoading ~= nil and itemProps.isLoading

	local joined = Cryo.Dictionary.join(itemStyleDefaults, itemProps.styleProps or {})
	local iconLabelSpacing = joined.iconLabelSpacing
	local iconSize = joined.iconSize
	local iconColorStyle = joined.iconColorStyle or {}
	local labelTypography = joined.labelTypography
	local labelColorStyle = joined.labelColorStyle
	local v = if not isLoading and icon then true else false
	local v2 = if not isLoading and onActivated then true else false
	local size
	if isLoading then
		if icon then
			size = math.max(iconSize, labelTypography.FontSize)
		else
			size = labelTypography.FontSize
		end
	end

	local icon2
	if v then
		if useTextAsIcon then
			icon2 = React.createElement("TextLabel", {
				LayoutOrder = if isReversed then 2 else 1,
				Size = UDim2.fromOffset(iconSize, iconSize),
				BackgroundTransparency = 1,
				Text = icon,
				TextXAlignment = Enum.TextXAlignment.Center,
				TextYAlignment = Enum.TextYAlignment.Center,
				FontFace = normalizeFontFace(labelTypography.Font),
				TextSize = iconSize,
				TextColor3 = iconColorStyle.Color3,
				TextTransparency = if iconColorStyle.Transparency then iconColorStyle.Transparency else 0,
				Selectable = false,
			})
		else
			icon2 = React.createElement(Label, {
				LayoutOrder = if isReversed then 2 else 1,
				Size = UDim2.fromOffset(iconSize, iconSize),
				Image = icon,
				ImageColor3 = iconColorStyle.Color3,
				ImageTransparency = if iconColorStyle.Transparency then iconColorStyle.Transparency else 0,
				BackgroundTransparency = 1,
				Selectable = false,
			})
		end
	end

	return React.createElement(v2 and "TextButton" or "Frame", {
		Text = v2 and "" or nil,
		AutoButtonColor = if v2 then false else nil,
		Size = UDim2.fromScale(1, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		LayoutOrder = layoutOrder,
		Selectable = if v2 then true else false,
		[React.Event.Activated] = if v2 then onActivated else nil,
	}, {
		ListLayout = React.createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			SortOrder = Enum.SortOrder.LayoutOrder,
			HorizontalAlignment = Enum.HorizontalAlignment.Left,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, iconLabelSpacing),
		}),
		Shimmer = if isLoading then React.createElement(Skeleton, {
			Size = UDim2.new(1, 0, 0, size),
		}) else nil,

		Icon = icon2,
		Label = if not isLoading
			then React.createElement("TextLabel", {
				LayoutOrder = if isReversed then 1 else 2,
				AutomaticSize = Enum.AutomaticSize.XY,
				Size = UDim2.fromScale(0, 0),
				BackgroundTransparency = 1,
				Text = labelText,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextYAlignment = Enum.TextYAlignment.Center,
				FontFace = normalizeFontFace(labelTypography.Font),
				TextSize = labelTypography.FontSize,
				TextColor3 = labelColorStyle.Color3,
				TextTransparency = labelColorStyle.Transparency,
				Selectable = false,
				OpenTypeFeatures = if UIBloxConfig.enableOpenTypeSupport and props.openTypeFeatures
					then props.openTypeFeatures
					else nil,
			})
			else nil,
	})
end

local function PlayerName(props)
	local style = useStyle()
	local position = props.position
	local anchorPoint = props.anchorPoint
	local size = props.size
	local automaticSize = props.automaticSize or Enum.AutomaticSize.Y
	local layoutOrder = props.layoutOrder

	local namesSpacing = props.namesSpacing or style.Tokens.Size.Size_100
	local displayNameItem = props.displayNameItem
	local userNameItem = props.userNameItem
	local vendorNameItem = props.vendorNameItem
	local aliasItem = props.aliasItem

	return React.createElement("Frame", {
		Position = position,
		AnchorPoint = anchorPoint,
		Size = size,
		AutomaticSize = automaticSize,
		BackgroundTransparency = 1,
		LayoutOrder = layoutOrder,
		Selectable = false,
	}, {
		ListLayout = React.createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Vertical,
			SortOrder = Enum.SortOrder.LayoutOrder,
			HorizontalAlignment = Enum.HorizontalAlignment.Left,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, namesSpacing),
		}),
		DisplayName = if displayNameItem
			then React.createElement(NameItem, {
				layoutOrder = 1,
				isReversed = true,
				itemProps = displayNameItem,
				itemStyleDefaults = getDisplayNameStyleDefaults(style.Tokens), -- inferred equivalent call
			})
			else nil,

		UserName = if userNameItem
			then React.createElement(NameItem, {
				layoutOrder = 2,
				itemProps = userNameItem,
				openTypeFeatures = if UIBloxConfig.enableOpenTypeSupport
					then OpenTypeSupport:getUserNameStylisticAlternative()
					else nil,

				itemStyleDefaults = getUserNameStyleDefaults(style.Tokens), -- inferred equivalent call
			})
			else nil,

		VendorName = if vendorNameItem
			then React.createElement(NameItem, {
				layoutOrder = 3,
				itemProps = vendorNameItem,
				itemStyleDefaults = getStyleDefaults(style.Tokens), -- inferred equivalent call
			})
			else nil,

		Alias = if aliasItem
			then React.createElement(NameItem, {
				layoutOrder = 4,
				itemProps = aliasItem,
				itemStyleDefaults = getStyleDefaults(style.Tokens), -- inferred equivalent call
			})
			else nil,
	})
end

return PlayerName