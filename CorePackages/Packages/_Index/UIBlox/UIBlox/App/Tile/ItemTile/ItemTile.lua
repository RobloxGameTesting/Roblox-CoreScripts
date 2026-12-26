local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent
local parent5 = parent4.Parent

local React = require(parent5.React)
local Cryo = require(parent5.Cryo)
local t = require(parent5.t)

local Images = require(parent4.App.ImageSet.Images)
local ItemRestrictionStatus = require(parent.ItemRestrictionStatus)
local ItemTileStatusIcon = require(parent.ItemTileStatusIcon)
local ItemTileStatus = require(parent.ItemTileStatus)
local ItemTileEnums = require(parent2.Enum.ItemTileEnums)
local ItemIcon = require(parent.ItemIcon)
local Tile = require(parent2.BaseTile.Tile)

local ItemTile = React.PureComponent:extend("ItemTile")

local function tileBannerUseValidator(props)
	if props.bannerText and props.footer then
		return false, "A custom footer and bannerText can't be used together"
	end

	return true
end

ItemTile.validateProps = t.strictInterface({
	footer = t.optional(t.table),

	name = t.optional(t.string),

	nameTextColor = t.optional(t.Color3),

	nameTextTransparency = t.optional(t.number),

	subtitle = t.optional(t.string),

	titleTextLineCount = t.optional(t.integer),

	innerPadding = t.optional(t.integer),

	titleTopPadding = t.optional(t.integer),

	subtitleTopPadding = t.optional(t.integer),

	footerTopPadding = t.optional(t.integer),

	onActivated = t.optional(t.callback),

	thumbnail = t.optional(t.string),

	backgroundImage = t.optional(t.union(t.string, t.table)),

	bannerText = t.optional(t.string),

	itemIconType = t.optional(ItemTileEnums.ItemIconType.isEnumValue),

	isSelected = t.optional(t.boolean),

	Selectable = t.optional(t.boolean),

	multiSelect = t.optional(t.boolean),

	isPremium = t.optional(t.boolean),

	restrictionTypes = t.optional(t.map(ItemTileEnums.Restriction.isEnumValue, t.boolean)),

	restrictionInfo = t.optional(t.table),

	hasRoundedCorners = t.optional(t.boolean),

	statusText = t.optional(t.string),

	statusStyle = t.optional(ItemTileEnums.StatusStyle.isEnumValue),

	NextSelectionLeft = t.optional(t.table),
	NextSelectionRight = t.optional(t.table),
	NextSelectionUp = t.optional(t.table),
	NextSelectionDown = t.optional(t.table),
	thumbnailRef = t.optional(t.table),
	textButtonRef = t.optional(t.table),
	inputBindings = t.optional(t.table),

	useMaxTitleHeight = t.optional(t.boolean),

	addSubtitleSpace = t.optional(t.boolean),

	titleFontStyle = t.optional(t.table),

	renderTileInset = t.optional(t.callback),

	hasVerifiedBadge = t.optional(t.boolean),

	[React.Tag] = t.optional(t.string),

	aspectRatio = t.optional(t.number),

	scaleType = t.optional(t.enum(Enum.ScaleType)),

	onThumbnailLoaded = t.optional(t.callback),

	isRoactGamepadEnabled = t.optional(t.boolean),
})

ItemTile.defaultProps = {
	titleTextLineCount = 2,
	innerPadding = 8,
	isSelected = false,
	multiSelect = false,
	isPremium = false,
	hasRoundedCorners = true,
	Selectable = false,
	isRoactGamepadEnabled = true,
}

local function isIconStatusStyle(statusStyle): boolean -- 1 equivalent call inferred from this helper
	return statusStyle == ItemTileEnums.StatusStyle.PendingIcon or statusStyle == ItemTileEnums.StatusStyle.AlertIcon
end

function ItemTile:render()
	assert(tileBannerUseValidator(self.props))
	local footer = self.props.footer
	local bannerText = self.props.bannerText
	local hasRoundedCorners = self.props.hasRoundedCorners
	local innerPadding = self.props.innerPadding
	local isPremium = self.props.isPremium
	local isSelected = self.props.isSelected
	local multiSelect = self.props.multiSelect
	local itemIconType = self.props.itemIconType
	local name = self.props.name
	local nameTextColor = self.props.nameTextColor
	local nameTextTransparency = self.props.nameTextTransparency
	local subtitle = self.props.subtitle
	local titleTopPadding = self.props.titleTopPadding
	local subtitleTopPadding = self.props.subtitleTopPadding
	local footerTopPadding = self.props.footerTopPadding
	local onActivated = self.props.onActivated
	local restrictionInfo = self.props.restrictionInfo
	local restrictionTypes = self.props.restrictionTypes
	local statusStyle = self.props.statusStyle
	local statusText = self.props.statusText
	local titleTextLineCount = self.props.titleTextLineCount
	local thumbnail = self.props.thumbnail
	local backgroundImage = self.props.backgroundImage
	local useMaxTitleHeight = self.props.useMaxTitleHeight
	local addSubtitleSpace = self.props.addSubtitleSpace
	local selectable = self.props.Selectable
	local titleFontStyle = self.props.titleFontStyle
	local renderTileInset = self.props.renderTileInset
	local aspectRatio = self.props.aspectRatio
	local scaleType = self.props.scaleType

	local flag = false
	local v = {}

	if itemIconType then
		flag = true

		v.ItemIconType = React.createElement(ItemIcon, { itemIconType = itemIconType })
	end

	if restrictionTypes then
		flag = true

		v.RestrictionStatus = React.createElement(ItemRestrictionStatus, {
			restrictionInfo = restrictionInfo,
			restrictionTypes = restrictionTypes,
		})
	end

	if statusText then
		flag = true

		v.Status = React.createElement(ItemTileStatus, {
			statusStyle = statusStyle,
			statusText = statusText,
		})
	end

	if isIconStatusStyle(statusStyle) then -- inferred equivalent call
		flag = true

		v.Status = React.createElement(ItemTileStatusIcon, { statusStyle = statusStyle })
	end

	return React.createElement(Tile, {
		bannerText = bannerText,
		footer = footer,
		hasRoundedCorners = hasRoundedCorners,
		innerPadding = innerPadding,
		isSelected = isSelected,
		Selectable = selectable,
		multiSelect = multiSelect,
		name = name,
		nameTextColor = nameTextColor,
		nameTextTransparency = nameTextTransparency,
		subtitle = subtitle,
		titleTopPadding = titleTopPadding,
		subtitleTopPadding = subtitleTopPadding,
		footerTopPadding = footerTopPadding,
		onActivated = onActivated,
		thumbnail = thumbnail,
		backgroundImage = backgroundImage,
		thumbnailOverlayComponents = flag and v or nil,
		titleIcon = isPremium and Images["icons/status/premium_small"] or nil,
		titleTextLineCount = titleTextLineCount,
		useMaxTitleHeight = useMaxTitleHeight,
		addSubtitleSpace = addSubtitleSpace,
		titleFontStyle = titleFontStyle,
		renderTileInset = renderTileInset,
		thumbnailAspectRatio = aspectRatio,
		thumbnailScaleType = scaleType,
		hasVerifiedBadge = self.props.hasVerifiedBadge,
		NextSelectionLeft = self.props.NextSelectionLeft,
		NextSelectionRight = self.props.NextSelectionRight,
		NextSelectionUp = self.props.NextSelectionUp,
		NextSelectionDown = self.props.NextSelectionDown,
		textButtonRef = self.props.textButtonRef,
		inputBindings = self.props.inputBindings,
		ref = self.props.thumbnailRef,
		[React.Tag] = self.props[React.Tag],
		onThumbnailLoaded = self.props.onThumbnailLoaded,
		isRoactGamepadEnabled = self.props.isRoactGamepadEnabled,
	})
end

return React.forwardRef(function(p, thumbnailRef)
	return React.createElement(
		ItemTile,
		Cryo.Dictionary.join(p, { thumbnailRef = thumbnailRef })
	)
end)