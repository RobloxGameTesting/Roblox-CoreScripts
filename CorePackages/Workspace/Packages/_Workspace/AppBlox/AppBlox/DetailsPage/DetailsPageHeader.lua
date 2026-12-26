local AppBlox = script:FindFirstAncestor("AppBlox")
local parent = AppBlox.Parent
local UIBlox = require(parent.UIBlox)
local Foundation = require(parent.Foundation)
local normalizeFontFace = Foundation.Utility.normalizeFontFace

local withStyle = UIBlox.Core.Style.withStyle
local ImageSetLabel = UIBlox.Core.ImageSet.ImageSetLabel

local Images = UIBlox.App.ImageSet.Images
local LoadableImage = UIBlox.App.Loading.LoadableImage
local ActionBar = UIBlox.App.Button.ActionBar

local DeviceType = require(parent.RobloxAppEnums).DeviceType

local Roact = require(parent.Roact)
local t = require(parent.t)

local DetailsPageTitleContent = require(script.Parent.DetailsPageTitleContent)

local FFlagLuaAppFixDetailsPageThumbnailRenderInPhone = require(parent.SharedFlags).FFlagLuaAppFixDetailsPageThumbnailRenderInPhone

local defineFastFlag = game:DefineFastFlag("LuaAppBottomAlignDetailsHeaderInfoFrame", false)

local fFlagUIBloxEnableActionBarButtonOverride = require(parent.SharedFlags).UIBlox.FFlagUIBloxEnableActionBarButtonOverride
local fFlagUIBloxAddTestIdToActionBar = require(parent.SharedFlags).UIBlox.FFlagUIBloxAddTestIdToActionBar

local DetailsPageHeader = Roact.PureComponent:extend("DetailsPageHeader")

DetailsPageHeader.defaultProps = {
	thumbnailHeight = 200,
	thumbnailAspectRatio = Vector2.new(1, 1),
	actionBarHeight = 48,
	actionBarWidth = 380,
}

DetailsPageHeader.validateProps = t.strictInterface({
	thumbnailImageUrl = t.optional(t.string),
	thumbnailAspectRatio = t.optional(t.Vector2),
	thumbnailHeight = t.optional(t.number),
	titleText = t.optional(t.string),
	subTitleText = t.optional(t.string),
	actionBarLabelText = t.optional(t.string),
	renderInfoContent = t.optional(t.callback),
	renderCustomHeader = t.optional(t.callback),

	headerBarBackgroundHeight = t.optional(t.number),
	sideMargin = t.optional(t.number),
	itemPadding = t.optional(t.number),
	bottomMargin = t.optional(t.number),
	gradientHeight = t.optional(t.number),
	thumbnailShadowHeight = t.optional(t.number),
	actionBarHeight = t.optional(t.number),
	actionBarWidth = t.optional(t.number),
	maxContentWidth = t.optional(t.number),

	actionBarProps = t.optional(t.table),
	renderActionBarLabelImpressionsDetector = t.optional(t.callback),
	scrollViewPositionChangedSignal = t.optional(t.table),

	deviceType = t.optional(t.string),
})

function DetailsPageHeader:init()
	self.actionBarLabelRef = Roact.createRef()
end

function DetailsPageHeader:renderThumbnail(p, p2: number, xOffset, yOffset)
	return Roact.createElement("Frame", {
		Size = UDim2.fromOffset(xOffset, yOffset),
		LayoutOrder = 1,
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 0, 1, 0),
		BackgroundTransparency = 1,
	}, {
		ThumbnailTile = Roact.createElement(LoadableImage, {
			cornerRadius = UDim.new(0, 8),
			Size = UDim2.fromScale(1, 1),
			Image = self.props.thumbnailImageUrl,
		}),
		DropShadow = if p2 > 0
			then Roact.createElement(ImageSetLabel, {
				Size = UDim2.new(1, 0, 0, 28),
				Position = UDim2.fromScale(0, 1),
				BackgroundTransparency = 1,
				Image = Images["component_assets/dropshadow_thumbnail_28"],
				ImageColor3 = p.Theme.DropShadow.Color,
				ImageTransparency = p.Theme.DropShadow.Transparency,
				ScaleType = Enum.ScaleType.Slice,
				SliceCenter = Rect.new(32, 0, 33, 1),
			})
			else nil,
	})
end

function DetailsPageHeader:renderDesktopMode(p)
	local thumbnailHeight = self.props.thumbnailHeight
	local xOffset = thumbnailHeight * (self.props.thumbnailAspectRatio.X / self.props.thumbnailAspectRatio.Y)
	local sideMargin = self.props.sideMargin or 48
	local itemPadding = self.props.itemPadding or 24
	local thumbnailShadowHeight = 28
	if self.props.thumbnailShadowHeight ~= nil then
		thumbnailShadowHeight = self.props.thumbnailShadowHeight
	end

	local createElement = Roact.createElement

	local props = {
		Size = UDim2.new(1, -(xOffset + sideMargin * 2), 1, 0),
		BackgroundTransparency = 1,
		AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = 2,
	}
	local children

	if self.props.renderCustomHeader then
		children = self.props.renderCustomHeader()
	else
		children = {
			Layout = Roact.createElement("UIListLayout", {
				SortOrder = Enum.SortOrder.LayoutOrder,
				FillDirection = Enum.FillDirection.Vertical,
				VerticalAlignment = if defineFastFlag then Enum.VerticalAlignment.Bottom else Enum.VerticalAlignment.Top,
				Padding = UDim.new(0, 16),
			}),
			TitleInfo = Roact.createElement(DetailsPageTitleContent, {
				titleText = self.props.titleText,
				subTitleText = self.props.subTitleText,
				renderInfoContent = self.props.renderInfoContent,
				verticalAlignment = Enum.VerticalAlignment.Top,
				layoutOrder = 1,
			}),
			ActonBarFrame = Roact.createElement("Frame", {
				Size = UDim2.fromOffset(self.props.actionBarWidth, self.props.actionBarHeight),
				BackgroundTransparency = 1,
				LayoutOrder = 2,
			}, {
				ActionBar = self.props.actionBarProps and Roact.createElement(ActionBar, {
					button = self.props.actionBarProps.button,
					buttonOverride = if fFlagUIBloxEnableActionBarButtonOverride
						then self.props.actionBarProps.buttonOverride
						else nil,

					icons = self.props.actionBarProps.icons,
					iconSize = self.props.actionBarProps.iconSize,
					buttonHeight = self.props.actionBarProps.buttonHeight,
					buttonPadding = self.props.actionBarProps.buttonPadding,
					textButtons = self.props.actionBarProps.textButtons,
					enableButtonAtStart = true,
					marginOverride = {
						left = 0,
						right = 0,
						top = 0,
						bottom = 0,
					},
					horizontalAlignment = Enum.HorizontalAlignment.Left,
					testId = fFlagUIBloxAddTestIdToActionBar and "--experience-details" or nil,
				}) or nil,
			}),
			ActionBarLabel = if self.props.actionBarLabelText
				then Roact.createElement("TextLabel", {
					Size = UDim2.new(1, 0, 0, 0),
					AutomaticSize = Enum.AutomaticSize.Y,
					Text = self.props.actionBarLabelText,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextWrapped = true,
					BackgroundTransparency = 1,
					FontFace = normalizeFontFace(p.Tokens.Typography.BodyLarge.Font),
					TextSize = p.Tokens.FontSize.FontSize_350,
					TextColor3 = p.Tokens.Color.Content.Emphasis.Color3,
					TextTransparency = p.Tokens.Color.Content.Emphasis.Transparency,
					LayoutOrder = 3,
					[Roact.Ref] = self.actionBarLabelRef,
				})
				else nil,

			ActionBarLabelImpressionsDetector = if self.props.actionBarLabelText and self.props.renderActionBarLabelImpressionsDetector
				then self.props.renderActionBarLabelImpressionsDetector(
					self.actionBarLabelRef,
					self.props.scrollViewPositionChangedSignal
				)
				else nil,
		}
	end

	local infoFrame = createElement("Frame", props, children)

	local padding = Roact.createElement("UIPadding", {
		PaddingLeft = UDim.new(0, sideMargin),
		PaddingRight = UDim.new(0, sideMargin),
		PaddingBottom = UDim.new(0, 16),
	})
	local roactCreateElement = Roact.createElement

	local props2 = {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Position = UDim2.fromScale(0.5, 1),
		AnchorPoint = Vector2.new(0.5, 1),
		BackgroundTransparency = 1,
	}
	local children2

	if self.props.renderCustomHeader then
		children2 = {
			CustomHeader = self.props.renderCustomHeader(),

			UISizeConstraint = if self.props.maxContentWidth
				then Roact.createElement("UISizeConstraint", {
					MaxSize = Vector2.new(self.props.maxContentWidth, math.huge),
				})
				else nil,
		}
	else
		children2 = {
			Layout = Roact.createElement("UIListLayout", {
				SortOrder = Enum.SortOrder.LayoutOrder,
				FillDirection = Enum.FillDirection.Horizontal,
				VerticalAlignment = Enum.VerticalAlignment.Bottom,
				Padding = UDim.new(0, itemPadding),
			}),
			ThumbnailTileFrame = self:renderThumbnail(
				p,
				thumbnailShadowHeight,
				xOffset,
				thumbnailHeight
			),
			InfoFrame = infoFrame,
			UISizeConstraint = if self.props.maxContentWidth
				then Roact.createElement("UISizeConstraint", {
					MaxSize = Vector2.new(self.props.maxContentWidth, math.huge),
				})
				else nil,
		}
	end

	local desktopMode = {
		Padding = padding,
		ContentFrame = roactCreateElement("Frame", props2, children2),
	}
	return desktopMode
end

function DetailsPageHeader:renderisPhone(p)
	local thumbnailHeight = self.props.thumbnailHeight
	local xOffset = thumbnailHeight * (self.props.thumbnailAspectRatio.X / self.props.thumbnailAspectRatio.Y)
	local sideMargin = self.props.sideMargin or 24

	if self.props.renderCustomHeader then
		return {
			Padding = Roact.createElement("UIPadding", {
				PaddingLeft = UDim.new(0, sideMargin),
				PaddingRight = UDim.new(0, sideMargin),
				PaddingBottom = UDim.new(0, 16),
			}),

			ContentFrame = Roact.createElement("Frame", {
				Size = UDim2.fromScale(1, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				AnchorPoint = Vector2.new(0, 1),
				Position = UDim2.fromScale(0, 1),
				BackgroundTransparency = 1,
			}, {
				Content = self.props.renderCustomHeader(),
			}),
		}
	end
	return {
		Padding = Roact.createElement("UIPadding", {
			PaddingLeft = UDim.new(0, sideMargin),
			PaddingRight = UDim.new(0, sideMargin),
			PaddingBottom = UDim.new(0, 16),
		}),
		ThumbnailTileFrame = if FFlagLuaAppFixDetailsPageThumbnailRenderInPhone
			then self:renderThumbnail(p, 0, xOffset, thumbnailHeight)
			else self:renderThumbnail(p, xOffset, thumbnailHeight),
	}
end

function DetailsPageHeader:render()
	local isPhone = self.props.deviceType == DeviceType.Phone

	local thumbnailHeight = self.props.thumbnailHeight
	local headerBarBackgroundHeight = self.props.headerBarBackgroundHeight or 80

	local gradientHeight = self.props.gradientHeight or thumbnailHeight + 16 - headerBarBackgroundHeight + 44
	local bottomMargin = self.props.bottomMargin

	return withStyle(function(p)
		local theme = p.Theme

		return Roact.createElement("Frame", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
		}, {
			Layout = Roact.createElement("UIListLayout", {
				SortOrder = Enum.SortOrder.LayoutOrder,
				FillDirection = Enum.FillDirection.Vertical,
				VerticalAlignment = Enum.VerticalAlignment.Bottom,
				HorizontalAlignment = Enum.HorizontalAlignment.Left,
			}),
			GradientBar = Roact.createElement("Frame", {
				Size = UDim2.new(1, 0, 0, gradientHeight),
				BackgroundColor3 = theme.BackgroundDefault.Color,
				AnchorPoint = Vector2.new(0, 1),
				BorderSizePixel = 0,
				LayoutOrder = 1,
			}, {
				Gradient = Roact.createElement("UIGradient", {
					Rotation = 270,
					Transparency = NumberSequence.new({
						NumberSequenceKeypoint.new(0, 0),
						NumberSequenceKeypoint.new(0.5, 0.25),
						NumberSequenceKeypoint.new(1, 1),
					}),
				}),
			}),
			BackgroundBar = Roact.createElement("Frame", {
				Size = UDim2.new(1, 0, 0, headerBarBackgroundHeight),
				Position = UDim2.fromScale(0, 1),
				AnchorPoint = Vector2.new(0, 1),
				BackgroundColor3 = theme.BackgroundDefault.Color,
				BackgroundTransparency = theme.BackgroundDefault.Transparency,
				BorderSizePixel = 0,
				LayoutOrder = 2,
			}, isPhone and self:renderisPhone(p, thumbnailHeight) or self:renderDesktopMode(
				p,
				thumbnailHeight
			)),
			Padding = if bottomMargin
				then Roact.createElement("Frame", {
					Size = UDim2.new(1, 0, 0, bottomMargin),
					BackgroundTransparency = 1,
					LayoutOrder = 3,
				})
				else nil,
		})
	end)
end

return DetailsPageHeader