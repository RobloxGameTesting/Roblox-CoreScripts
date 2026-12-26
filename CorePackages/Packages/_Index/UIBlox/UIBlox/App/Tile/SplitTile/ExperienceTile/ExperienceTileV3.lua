local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent
local parent5 = parent4.Parent
local core = parent5.Core
local parent6 = parent5.Parent

local Cryo = require(parent6.Cryo)
local React = require(parent6.React)
local Roact = require(parent6.Roact)
local getControlStateColor = require(parent5.Utility.getControlStateColor)
local setDefault = require(parent5.Utility.setDefault)

local useStyle = require(core.Style.useStyle)
local Interactable = require(core.Control.Interactable)
local useControlState = require(core.Control.useControlState)
local StyleTypes = require(parent4.Style.StyleTypes)
local Fonts = require(parent4.Style.Fonts)
local useCursor = require(parent4.SelectionCursor.useCursor)

local Constants = require(parent.Constants)
local ExperienceActionRow = require(parent.ExperienceActionRow)
local AspectRatioMode = require(parent.Enum.AspectRatioMode)
local getAspectRatio = require(parent.getAspectRatio)
local VerticalTile = require(parent2.VerticalTile.VerticalTile)
local TileContentPanel = require(parent2.TileContentPanel)
local VerticalTileThumbnail = require(parent2.VerticalTile.VerticalTileThumbnail)

local function renderContentWithPadding(p, padding, p2, p3)
	return React.createElement(
		p,
		Cryo.Dictionary.join({
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundTransparency = 1,
		}, p2),
		{
			Padding = React.createElement("UIPadding", {
				PaddingLeft = UDim.new(0, padding.Left),
				PaddingRight = UDim.new(0, padding.Right),
				PaddingTop = UDim.new(0, padding.Top),
				PaddingBottom = UDim.new(0, padding.Bottom),
			}),
			Content = Roact.createFragment(p3),
		}
	)
end

local function getFinalAspectRatioMode(thumbnailAspectRatioOverride, flag: boolean) -- 1 equivalent call inferred from this helper
	if thumbnailAspectRatioOverride ~= nil then
		if flag then
			return AspectRatioMode.Wide
		end
		return thumbnailAspectRatioOverride
	end

	if flag then
		return AspectRatioMode.Wide
	end
	return AspectRatioMode.Square
end

local function ExperienceTileV3(props)
	local style = useStyle()
	local offset = setDefault(props.footerHeight, Constants.DEFAULT_FOOTER_HEIGHT)
	local isHoverEnabled = setDefault(props.isHoverEnabled, false)
	local hasBackground = setDefault(props.hasBackground, true)
	local defaultStyleProps = Constants.getDefaultStyleProps(style)
	local joined = Cryo.Dictionary.join(defaultStyleProps, props.styleProps or {})
	local backgroundColor = joined.backgroundColor
	local border = joined.border
	local dropShadow = joined.dropShadow
	local topContentPadding = joined.topContentPadding
	local bottomContentPadding = joined.bottomContentPadding
	local overlayColors = joined.overlayColors
	local selectionCursorPadding = joined.selectionCursorPadding
	local contentTitlePadding = joined.contentTitlePadding
	local contentTitleFont = joined.contentTitleFont
	local textLineCount = setDefault(props.contentTextLineCount, Constants.DEFAULT_TEXT_LINE_COUNT)

	local renderTopContent = React.useCallback(function(flag: boolean)
		flag = flag and not style.Settings.ReducedMotion

		local finalAspectRatioMode = getFinalAspectRatioMode(props.thumbnailAspectRatioOverride, flag) -- inferred equivalent call
		local aspectRatio = getAspectRatio(finalAspectRatioMode)
		local thumbnail
		if finalAspectRatioMode == AspectRatioMode.Wide then
			thumbnail = props.wideThumbnail
		else
			thumbnail = props.thumbnail
		end
		return renderContentWithPadding("Frame", topContentPadding, {
			Size = UDim2.new(1, 0, aspectRatio, 0),
			SizeConstraint = Enum.SizeConstraint.RelativeXX,
			ZIndex = 3,
		}, {
			Thumbnail = React.createElement(VerticalTileThumbnail, {
				aspectRatio = aspectRatio,
				border = border,
				isTopRounded = true,
				isBottomRounded = not hasBackground,
				thumbnail = thumbnail,
			}),
			TopContentOverlay = if props.renderTopContentOverlay ~= nil
				then Roact.createFragment((props.renderTopContentOverlay(flag, border)))
				else nil,
		})
	end, {
		props.renderTopContentOverlay,
		props.wideThumbnail,
		props.thumbnail,
		props.thumbnailAspectRatioOverride,
		topContentPadding,
		border,
		hasBackground,
	})

	local renderBottomContent = React.useCallback(function(flag: boolean)
		local rounded = math.floor(
			textLineCount * contentTitleFont.RelativeSize * style.Font.BaseSize + contentTitlePadding
		)

		local sum = rounded + offset + bottomContentPadding.Top + bottomContentPadding.Bottom
		if props.renderBottomContent ~= nil then
			return renderContentWithPadding("Frame", bottomContentPadding, {
				Size = UDim2.new(1, 0, 0, sum),
			}, {
				BottomContent = props.renderBottomContent(flag, border),
			})
		end
		return React.createElement(TileContentPanel, {
			contentTitle = props.experienceName,
			panelHeight = UDim.new(0, sum),
			outerPadding = bottomContentPadding,
			footerHeight = UDim.new(0, offset),
			textLineCount = textLineCount,
			titleFont = contentTitleFont,
			titlePadding = contentTitlePadding,
			contentFooter = if flag then props.footer else nil,
			hasSidePadding = true,
		})
	end, {
		props.experienceName,
		props.renderBottomContent,
		props.footer,
		textLineCount,
		contentTitlePadding,
		bottomContentPadding,
		offset,
		contentTitleFont,
		border,
		style,
	})

	local renderFooterRow = React.useCallback(function(flag: boolean?)
		if props.renderBottomContent ~= nil then
			return nil
		end
		if flag then
			if props.renderActionRow ~= nil then
				return props.renderActionRow()
			end
			return React.createElement(ExperienceActionRow, props.actionRowProps)
		end

		local yOffset = offset + bottomContentPadding.Top + bottomContentPadding.Bottom
		return renderContentWithPadding("Frame", bottomContentPadding, {
			Size = UDim2.new(1, 0, 0, yOffset),
			Position = UDim2.new(0, 0, 1, 0),
			AnchorPoint = Vector2.new(0, 1),
		}, {
			FooterContent = React.createElement("Frame", {
				Size = UDim2.new(1, 0, 0, 0),
				Position = UDim2.new(0, 0, 1, 0),
				AnchorPoint = Vector2.new(0, 1),
				BackgroundTransparency = 1,
				AutomaticSize = Enum.AutomaticSize.Y,
			}, { Footer = props.footer }),
		})
	end, {
		props.footer,
		props.actionRowProps,
		props.renderBottomContent,
		props.renderActionRow,
		bottomContentPadding,
		offset,
	})

	local controlState, onStateChanged = useControlState()

	local selectionImageObject = useCursor(border.CornerRadius)
	local controlStateColor = getControlStateColor(controlState, overlayColors)
	local color, transparency

	if controlStateColor ~= nil then
		color = controlStateColor.Color
		transparency = controlStateColor.Transparency
	else
		color = nil
		transparency = 1
	end
	return renderContentWithPadding(Interactable, selectionCursorPadding, {
		Size = UDim2.new(1, 0, 1, 0),
		SelectionImageObject = selectionImageObject,
		onStateChanged = onStateChanged,
		isDisabled = props.isDisabled,
		[React.Event.Activated] = props.onActivated,
		[React.Event.SelectionGained] = props.onSelectionGained,
		[React.Event.SelectionLost] = props.onSelectionLost,
	}, {
		VerticalTile = React.createElement(VerticalTile, {
			hasBackground = hasBackground,
			hasOutline = setDefault(props.hasOutline, true),
			isHoverEnabled = isHoverEnabled,
			hoverDelay = props.hoverDelay,
			onHoverChanged = props.onHoverChanged,
			isOverlayVisible = false,
			isActive = false,
			renderTopContent = renderTopContent,
			renderBottomContent = renderBottomContent,
			renderFooterRow = renderFooterRow,
			reservedBottomHeight = 0,
			backgroundColor = backgroundColor,
			border = border,
			dropShadow = dropShadow,
		}),
		OverlayColor = React.createElement("Frame", {
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundColor3 = color,
			ZIndex = 10,
			BackgroundTransparency = transparency,
		}, {
			Corner = React.createElement("UICorner", { CornerRadius = border.CornerRadius }),
		}),
	})
end

return ExperienceTileV3