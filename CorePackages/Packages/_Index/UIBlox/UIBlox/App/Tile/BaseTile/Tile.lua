local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent
local parent5 = parent4.Parent

local RoactGamepad = require(parent5.RoactGamepad)

local React = require(parent5.React)
local Cryo = require(parent5.Cryo)
local t = require(parent5.t)
local withStyle = require(parent4.Core.Style.withStyle)
local validateFontInfo = require(parent4.Core.Style.Validator.validateFontInfo)
local validateTypographyInfo = require(parent4.Core.Style.Validator.validateTypographyInfo)
local GetTextSize = require(parent4.Core.Text.GetTextSize)
local GetFontFromFontStyle = require(parent4.Core.Text.GetFontFromFontStyle)
local GetWrappedTextWithIcon = require(parent4.Core.Text.GetWrappedTextWithIcon)
local withTextSizeOffset = require(parent4.Core.Style.withTextSizeOffset)

local CursorKind = require(parent3.SelectionImage.CursorKind)
local withSelectionCursorProvider = require(parent3.SelectionImage.withSelectionCursorProvider)
local useCursor = require(parent4.App.SelectionCursor.useCursor)

local TileName = require(parent.TileName)
local TileThumbnail = require(parent.TileThumbnail)
local TileBanner = require(parent.TileBanner)
local StyledTextLabel = require(parent3.Text.StyledTextLabel)
local Images = require(parent4.App.ImageSet.Images)
local Interactable = require(parent4.Core.Control.Interactable)

local udim = UDim.new(0, 10)

local Tile = React.PureComponent:extend("Tile")

local strictInterface = t.strictInterface({
	footer = t.optional(t.table),

	name = t.optional(t.string),

	nameTextColor = t.optional(t.Color3),

	nameTextTransparency = t.optional(t.number),

	nameOverThumbnail = t.optional(t.boolean),

	titleRichText = t.optional(t.boolean),

	subtitle = t.optional(t.string),

	hasVerifiedBadge = t.optional(t.boolean),

	titleTextLineCount = t.optional(t.integer),

	innerPadding = t.optional(t.number),

	titleTopPadding = t.optional(t.number),

	subtitleTopPadding = t.optional(t.number),

	footerTopPadding = t.optional(t.number),

	onActivated = t.optional(t.callback),

	thumbnail = t.optional(t.union(t.string, t.table)),

	thumbnailSize = t.optional(t.UDim2),

	thumbnailFrameSize = t.optional(t.UDim2),

	thumbnailColor = t.optional(t.Color3),

	thumbnailTransparency = t.optional(t.number),

	thumbnailAspectRatio = t.optional(t.number),

	thumbnailScaleType = t.optional(t.enum(Enum.ScaleType)),

	bannerText = t.optional(t.string),

	backgroundImage = t.optional(t.union(t.string, t.table)),

	isSelected = t.optional(t.boolean),

	Selectable = t.optional(t.boolean),

	multiSelect = t.optional(t.boolean),

	isDisabled = t.optional(t.boolean),

	hasRoundedCorners = t.optional(t.boolean),

	titleIcon = t.optional(t.table),

	thumbnailOverlayComponents = t.optional(t.table),

	NextSelectionLeft = t.optional(t.table),
	NextSelectionRight = t.optional(t.table),
	NextSelectionUp = t.optional(t.table),
	NextSelectionDown = t.optional(t.table),
	thumbnailRef = t.optional(t.table),
	textButtonRef = t.optional(t.table),
	inputBindings = t.optional(t.table),

	useMaxTitleHeight = t.optional(t.boolean),

	addSubtitleSpace = t.optional(t.boolean),

	titleFontStyle = t.optional(t.union(validateFontInfo, validateTypographyInfo)),

	subtitleFontStyle = t.optional(t.union(validateFontInfo, validateTypographyInfo)),

	renderTileInset = t.optional(t.callback),

	[React.Tag] = t.optional(t.string),

	cursor = t.optional(t.any),

	isCircular = t.optional(t.boolean),

	horizontalAlignment = t.optional(t.EnumItem),

	openTypeFeatures = t.optional(t.string),

	onThumbnailLoaded = t.optional(t.callback),

	isRoactGamepadEnabled = t.optional(t.boolean),
})

local function tileBannerUseValidator(p)
	if p.bannerText and p.footer then
		return false, "A custom footer and bannerText can't be used together"
	end

	return true
end

Tile.validateProps = t.intersection(strictInterface, tileBannerUseValidator)

Tile.defaultProps = {
	titleTextLineCount = 2,
	innerPadding = 8,
	titleTopPadding = 0,
	subtitleTopPadding = 0,
	footerTopPadding = 0,
	isSelected = false,
	multiSelect = false,
	isDisabled = false,
	hasRoundedCorners = true,
	Selectable = false,
	isCircular = false,
	horizontalAlignment = nil,
	thumbnailFrameSize = UDim2.new(1, 0, 1, 0),
	titleRichText = false,
	isRoactGamepadEnabled = true,
}

function Tile:init()
	self.state = {
		tileWidth = 0,
		tileHeight = 0,
	}

	function self.onAbsoluteSizeChange(guiObject)
		local x = guiObject.AbsoluteSize.X
		local y = guiObject.AbsoluteSize.Y
		self:setState({
			tileWidth = x,
			tileHeight = y,
		})
	end
end

function Tile:render()
	local footer = self.props.footer
	local name = self.props.name
	local subtitle = self.props.subtitle
	local hasVerifiedBadge = self.props.hasVerifiedBadge
	local titleTextLineCount = self.props.titleTextLineCount
	local innerPadding = self.props.innerPadding
	local titleTopPadding = self.props.titleTopPadding
	local subtitleTopPadding = self.props.subtitleTopPadding
	local footerTopPadding = self.props.footerTopPadding
	local onActivated = self.props.onActivated
	local thumbnail = self.props.thumbnail
	local thumbnailSize = self.props.thumbnailSize
	local thumbnailFrameSize = self.props.thumbnailFrameSize
	local thumbnailColor = self.props.thumbnailColor
	local thumbnailTransparency = self.props.thumbnailTransparency
	local bannerText = self.props.bannerText
	local hasRoundedCorners = self.props.hasRoundedCorners
	local isSelected = self.props.isSelected
	local multiSelect = self.props.multiSelect
	local isDisabled = self.props.isDisabled
	local titleIcon = self.props.titleIcon
	local thumbnailOverlayComponents = self.props.thumbnailOverlayComponents
	local backgroundImage = self.props.backgroundImage
	local useMaxTitleHeight = self.props.useMaxTitleHeight
	local addSubtitleSpace = self.props.addSubtitleSpace
	local horizontalAlignment = self.props.horizontalAlignment

	return withTextSizeOffset(function(x)
		return withStyle(function(p)
			return withSelectionCursorProvider(function(callback)
				local font = p.Font
				local theme = p.Theme

				local tileHeight = self.state.tileHeight
				local tileWidth = self.state.tileWidth

				local titleFontStyle = self.props.titleFontStyle or font.Header2
				local titleRichText = self.props.titleRichText
				local subtitleFontStyle = self.props.subtitleFontStyle or font.CaptionHeader

				local v
				if titleFontStyle.RelativeSize then
					v = font.BaseSize * titleFontStyle.RelativeSize
				else
					v = titleFontStyle.FontSize
				end

				local v2
				if subtitleFontStyle.RelativeSize then
					v2 = font.BaseSize * subtitleFontStyle.RelativeSize
				else
					v2 = subtitleFontStyle.FontSize
				end

				local _ = math.ceil(v * titleTextLineCount)
				local maxHeight = math.ceil((v + x) * titleTextLineCount)

				local difference = tileHeight
					- tileWidth / (self.props.thumbnailAspectRatio or 1)
					- innerPadding
					- maxHeight
					- innerPadding
				local yOffset = difference - titleTopPadding
				local _ = Vector2.new(0, 0)
				local vector
				local yOffset2 = 0

				if addSubtitleSpace then
					vector = Vector2.new(0, maxHeight)
					yOffset2 = math.ceil(v2) + x
					yOffset -= yOffset2
				else
					if useMaxTitleHeight then
						vector = Vector2.new(0, maxHeight)
					else
						local name2 = name or ""

						local font2 = GetFontFromFontStyle(titleFontStyle)

						if titleIcon then
							local ratio = titleIcon.ImageRectSize.X / Images.ImagesResolutionScale

							name2 = GetWrappedTextWithIcon(name2, v, font2, ratio, 4)
						end
						vector = GetTextSize(
							name2,
							v,
							font2,
							Vector2.new(tileWidth, maxHeight)
						)
						vector = Vector2.new(vector.X, math.min(vector.Y, maxHeight))
					end

					if subtitle ~= nil and subtitle ~= "" then
						yOffset2 = math.ceil(v2) + x
						yOffset -= yOffset2
					end
				end

				yOffset = math.max(0, yOffset)

				local flag = footer ~= nil or bannerText ~= nil

				local renderTileInset = self.props.renderTileInset

				local udim_2 = UDim2.new(1, 0, 0, vector.Y + yOffset2 + titleTopPadding)
				local nameOverThumbnailPadding
				if self.props.nameOverThumbnail then
					udim_2 = UDim2.new(0, tileWidth - 10, 0, -(vector.Y + 20))
					nameOverThumbnailPadding = React.createElement("UIPadding", {
						PaddingLeft = UDim.new(0, 10),
					})
				end

				local inputBindings = self.props.inputBindings
				if not inputBindings then
					inputBindings = not isDisabled
						and onActivated
						and {
							Activate = RoactGamepad.Input.onBegin(Enum.KeyCode.ButtonA, onActivated),
						}
						or nil
				end

				return React.createElement(Interactable, {
					Size = UDim2.new(1, 0, 1, 0),
					BackgroundTransparency = 1,
					Selectable = self.props.Selectable,
					[React.Event.Activated] = if isDisabled then nil else onActivated,
					[React.Change.AbsoluteSize] = self.onAbsoluteSizeChange,
					ref = self.props.textButtonRef,
					SelectionImageObject =
						if self.props.cursor then self.props.cursor else callback(CursorKind.RoundedRect),
				}, {
					UIListLayout = React.createElement("UIListLayout", {
						FillDirection = Enum.FillDirection.Vertical,
						SortOrder = Enum.SortOrder.LayoutOrder,
						Padding = UDim.new(0, innerPadding),
						HorizontalAlignment = if not self.props.nameOverThumbnail then horizontalAlignment else nil,
					}),
					Thumbnail = React.createElement(
						if self.props.isRoactGamepadEnabled then RoactGamepad.Focusable.Frame else "Frame",
						{
							Size = thumbnailFrameSize,
							SizeConstraint = Enum.SizeConstraint.RelativeXX,
							BackgroundTransparency = 1,
							LayoutOrder = 1,

							NextSelectionLeft = self.props.NextSelectionLeft,
							NextSelectionRight = self.props.NextSelectionRight,
							NextSelectionUp = self.props.NextSelectionUp,
							NextSelectionDown = self.props.NextSelectionDown,
							ref = self.props.thumbnailRef,
							[React.Tag] = self.props[React.Tag],
							SelectionImageObject =
								if self.props.cursor then self.props.cursor else callback(CursorKind.RoundedRectNoInset),
							inputBindings = if self.props.isRoactGamepadEnabled then inputBindings else nil,
						},
						{
							Image = React.createElement(TileThumbnail, {
								Image = thumbnail,
								hasRoundedCorners = hasRoundedCorners,
								cornerRadius = if self.props.isCircular then UDim.new(0.5, 0) else udim,

								isSelected = isSelected,
								multiSelect = multiSelect,
								overlayComponents = thumbnailOverlayComponents,
								imageSize = thumbnailSize,
								imageColor = thumbnailColor,
								imageTransparency = thumbnailTransparency,
								backgroundImage = backgroundImage,
								scaleType = self.props.thumbnailScaleType,
								onThumbnailLoaded = self.props.onThumbnailLoaded,
							}),
							TileInset = renderTileInset and renderTileInset() or nil,
							UIAspectRatioConstraint = if self.props.thumbnailAspectRatio ~= nil
								then React.createElement("UIAspectRatioConstraint", {
									AspectRatio = self.props.thumbnailAspectRatio,
									AspectType = Enum.AspectType.ScaleWithParentSize,
								})
								else nil,
						}
					),

					TitleArea = React.createElement("Frame", {
						Size = udim_2,
						BackgroundTransparency = 1,
						LayoutOrder = 2,
					}, {
						TitleTopPadding = React.createElement("UIPadding", {
							PaddingTop = UDim.new(0, titleTopPadding),
						}),
						UIListLayout = React.createElement("UIListLayout", {
							FillDirection = Enum.FillDirection.Vertical,
							SortOrder = Enum.SortOrder.LayoutOrder,
							Padding = UDim.new(0, subtitleTopPadding),
							HorizontalAlignment = horizontalAlignment,
						}),
						NameOverThumbnailPadding = nameOverThumbnailPadding,
						Name = titleTextLineCount > 0 and tileWidth > 0 and React.createElement(TileName, {
							titleIcon = titleIcon,
							name = name,
							nameTextColor = self.props.nameTextColor,
							nameTextTransparency = self.props.nameTextTransparency,
							hasVerifiedBadge = hasVerifiedBadge,
							maxHeight = maxHeight,
							maxWidth = tileWidth,
							LayoutOrder = 1,
							useMaxHeight = useMaxTitleHeight,
							titleFontStyle = titleFontStyle,
							richText = titleRichText,
							horizontalAlignment = horizontalAlignment,
						}),
						Subtitle = subtitle ~= "" and subtitle ~= nil and React.createElement(StyledTextLabel, {
							size = UDim2.new(0, 0, 0, yOffset2),
							automaticSize = Enum.AutomaticSize.X,
							text = subtitle,
							colorStyle = theme.TextDefault,
							fontStyle = subtitleFontStyle,
							openTypeFeatures = self.props.openTypeFeatures,
							layoutOrder = 2,
							fluidSizing = false,
							textTruncate = Enum.TextTruncate.AtEnd,
							richText = false,
							lineHeight = 1,
						}),
					}),
					FooterContainer = flag and React.createElement("Frame", {
						Size = UDim2.new(1, 0, 0, yOffset),
						BackgroundTransparency = 1,
						LayoutOrder = 3,
					}, {
						FooterTopPadding = React.createElement("UIPadding", {
							PaddingTop = UDim.new(0, footerTopPadding),
						}),
						Banner = bannerText and React.createElement(TileBanner, {
							bannerText = bannerText,
						}),
						Footer = not bannerText and footer,
					}),
				})
			end)
		end)
	end)
end

local function fn(p)
	local cursor = useCursor(udim)
	local joined = Cryo.Dictionary.join({ cursor = cursor }, p)
	return React.createElement(Tile, joined)
end

return React.forwardRef(function(p, thumbnailRef)
	return React.createElement(
		fn,
		Cryo.Dictionary.join(p, { thumbnailRef = thumbnailRef })
	)
end)