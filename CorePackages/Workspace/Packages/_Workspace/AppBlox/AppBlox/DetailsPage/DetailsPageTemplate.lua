local AppBlox = script:FindFirstAncestor("AppBlox")
local parent = AppBlox.Parent
local UIBlox = require(parent.UIBlox)

local Cryo = require(parent.Cryo)
local React = require(parent.React)
local Roact = require(parent.Roact)
local t = require(parent.t)
local Foundation = require(parent.Foundation)
local useTokens = Foundation.Hooks.useTokens

local withStyle = UIBlox.Core.Style.withStyle
local LoadableImage = UIBlox.App.Loading.LoadableImage

local Images = UIBlox.App.ImageSet.Images
local IconButton = UIBlox.App.Button.IconButton
local IconSize = UIBlox.App.ImageSet.Enum.IconSize
local getIconSize = UIBlox.App.ImageSet.getIconSize
local getIconSizeUDim2 = UIBlox.App.ImageSet.getIconSizeUDim2
local VerticalScrollView = UIBlox.App.Container.VerticalScrollView
local ActionBar = UIBlox.App.Button.ActionBar
local StickyActionBar = require(script.Parent.Parent.StickyActionBar)
local DeviceType = require(parent.RobloxAppEnums).DeviceType
local useLastInputMode = require(parent.FocusNavigationUtils).useLastInputMode
local AppCommonLib = require(parent.AppCommonLib)
local Signal = AppCommonLib.Signal

local getPlatformConfig = require(script.Parent.getPlatformConfig)
local DetailsPageHeader = require(script.Parent.DetailsPageHeader)
local DetailsPageBody = require(script.Parent.DetailsPageBody)
local validateDetailsPageComponentList = require(script.Parent.validateDetailsPageComponentList)
local useAnimateScrollViewToSelection = require(AppBlox.useAnimateScrollViewToSelection)
local getTestId = require(parent.RoactUtils).getTestId

local FFlagLuaAppFixDetailsPageThumbnailRenderInPhone = require(parent.SharedFlags).FFlagLuaAppFixDetailsPageThumbnailRenderInPhone
local FFlagLuaAppFixSDPLayout = require(parent.SharedFlags).FFlagLuaAppFixSDPLayout
local FFlagLuaAppAddTestIdsForArrow = require(parent.SharedFlags).FFlagLuaAppAddTestIdsForArrow
local FFlagLuaAppEdpConsoleMediaGalleryVideo = require(parent.SharedFlags).FFlagLuaAppEdpConsoleMediaGalleryVideo

local DetailsPageTemplate = Roact.PureComponent:extend("DetailsPageTemplate")

local function applyTokenScaling(height: number, foundationTokens) -- 3 equivalent calls inferred from this helper
	return height * foundationTokens.Stroke.Standard
end

DetailsPageTemplate.validateProps = t.strictInterface({
	foundationTokens = t.table,

	thumbnailImageUrl = t.optional(t.string),

	thumbnailHeight = t.optional(t.number),

	thumbnailAspectRatio = t.optional(t.Vector2),

	thumbnailShadowHeight = if FFlagLuaAppFixDetailsPageThumbnailRenderInPhone then t.optional(t.number) else nil,

	titleText = t.optional(t.string),

	subTitleText = t.optional(t.string),

	actionBarLabelText = t.optional(t.string),

	renderInfoContent = t.optional(t.callback),

	renderCustomHeader = t.optional(t.callback),

	actionBarProps = t.optional(t.table),

	actionBarWidth = t.optional(t.number),
	actionBarHeight = t.optional(t.number),

	renderActionBarLabelImpressionsDetector = t.optional(t.callback),

	componentList = t.optional(validateDetailsPageComponentList),

	dualPanelBreakpoint = t.optional(t.number),

	sideMargin = t.optional(t.number),
	bodyClipsDescendants = t.optional(t.boolean),

	maxContentWidth = t.optional(t.number),

	startingOffsetPosition = t.optional(t.number),

	headerBarBackgroundHeight = t.optional(t.number),
	onClose = t.callback,

	bannerPlaceholderGradient = t.optional(t.table),

	bannerImageUrl = t.optional(t.string),

	isFullscreen = t.optional(t.boolean),

	renderFullscreenContent = t.optional(t.callback),

	deviceType = t.optional(t.string),

	isMobile = t.optional(t.boolean),

	tokens = t.optional(t.table),

	containerRef = t.optional(t.union(t.table, t.callback)),

	backgroundFrameSize = t.optional(t.UDim2),

	scrollingFrameRef = t.optional(t.table),

	disableScrollingForFocusNav = t.optional(t.boolean),

	gradientHeight = t.optional(t.number),

	backgroundImageTransparency = t.optional(t.number),

	disableBackgroundAspectRatio = t.optional(t.boolean),

	bodyContainerSafeAreaSize = if FFlagLuaAppFixSDPLayout then t.optional(t.UDim2) else nil,

	backgroundImageSize = if FFlagLuaAppFixSDPLayout then t.optional(t.UDim2) else nil,

	headerPadding = if FFlagLuaAppFixSDPLayout then t.optional(t.number) else nil,

	disableStickyActionBar = t.optional(t.boolean),

	hideCloseButton = t.optional(t.boolean),

	backgroundContentOverride = if FFlagLuaAppEdpConsoleMediaGalleryVideo then t.optional(t.table) else nil,
})

DetailsPageTemplate.defaultProps = {
	deviceType = DeviceType.Desktop,
	isFullscreen = false,
}

local function getHeaderPaddingHeight(data, p: number) -- 4 equivalent calls inferred from this helper
	local platformConfig = getPlatformConfig(data.deviceType)
	local v
	if data.headerBarBackgroundHeight then
		v = data.headerBarBackgroundHeight
	else
		v = applyTokenScaling(platformConfig.headerBarBackgroundHeight, data.foundationTokens) -- inferred equivalent call
	end

	return p - v
end

function DetailsPageTemplate:init()
	self.containerRef = Roact.createRef()
	self.scrollingFrameRef = self.props.scrollingFrameRef
	self.scrolled = false
	self.scrollViewPositionChangedSignal = Signal.new()
	self.state = {
		showStickyActionTopBar = false,
		backgroundHeight = 500,
		containerSize = Vector2.new(500, 500),
		backgroundComponentPosition = 250,
	}

	function self.onContainerSizeChange(guiObject)
		self:setState({ containerSize = guiObject.AbsoluteSize })
	end

	function self.onBackgroundComponentFrameSizeChange(guiObject)
		self:setState(function(_, data)
			local y = guiObject.AbsoluteSize.Y
			local headerPaddingHeight = getHeaderPaddingHeight(data, y) -- inferred equivalent call
			return {
				backgroundHeight = y,
				backgroundComponentPosition = math.max(0, headerPaddingHeight) / 2,
			}
		end)
	end

	function self.canvasPositionChange(scrollingFrame)
		self.scrollViewPositionChangedSignal:fire()
		self.scrolled = true
		self:setState(function(p, data)
			local headerPaddingHeight = getHeaderPaddingHeight(data, p.backgroundHeight) -- inferred equivalent call

			local backgroundComponentPosition = math.max(0, headerPaddingHeight - scrollingFrame.CanvasPosition.Y) / 2

			if headerPaddingHeight < scrollingFrame.CanvasPosition.Y then
				if
					p.showStickyActionTopBar == false
					and self.props.deviceType ~= DeviceType.Phone
					and not self.props.disableStickyActionBar
				then
					return { showStickyActionTopBar = true }
				end

				return nil
			end

			if p.showStickyActionTopBar == true then
				return {
					showStickyActionTopBar = false,
					backgroundComponentPosition = backgroundComponentPosition,
				}
			end

			return { backgroundComponentPosition = backgroundComponentPosition }
		end)
	end
end

function DetailsPageTemplate:render()
	local isPhone = self.props.deviceType == DeviceType.Phone
	local platformConfig = getPlatformConfig(self.props.deviceType)

	local thumbnailHeight = if self.props.thumbnailHeight
		then self.props.thumbnailHeight
		else applyTokenScaling(platformConfig.thumbnailHeight, self.props.foundationTokens) -- inferred equivalent call
	local headerBarBackgroundHeight = if self.props.headerBarBackgroundHeight
		then self.props.headerBarBackgroundHeight
		else applyTokenScaling(platformConfig.headerBarBackgroundHeight, self.props.foundationTokens) -- inferred equivalent call
	local sideMargin = if self.props.sideMargin then self.props.sideMargin else platformConfig.sideMargin
	local dualPanelBreakpoint =
		if self.props.dualPanelBreakpoint then self.props.dualPanelBreakpoint else platformConfig.dualPanelBreakpoint

	local yOffset = FFlagLuaAppFixSDPLayout and self.props.headerPadding
		or getHeaderPaddingHeight(self.props, self.state.backgroundHeight) -- inferred equivalent call
	local backgroundComponentPosition = self.state.backgroundComponentPosition
	local containerSize = self.state.containerSize

	local isFullscreen = self.props.isFullscreen
	local renderFullscreenContent = self.props.renderFullscreenContent
	local v = if not isPhone and isFullscreen and renderFullscreenContent then true else false
	return withStyle(function(p)
		local theme = p.Theme
		local flag = self.props.bannerImageUrl == nil
		local bannerPlaceholderGradient = self.props.bannerPlaceholderGradient or {
			Rotation = 90,
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, theme.BackgroundMuted.Color),
				ColorSequenceKeypoint.new(1, theme.BackgroundUIDefault.Color),
			}),
		}

		local yOffset2 = isPhone and (getIconSize(IconSize.Large) + 22) / 2 or headerBarBackgroundHeight / 2

		local actionBarProps = isPhone and self.props.actionBarProps

		return Roact.createElement("TextButton", {
			Text = "",
			Selectable = false,
			AutoButtonColor = false,
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = theme.BackgroundDefault.Color,
			BackgroundTransparency = theme.BackgroundDefault.Transparency,
			BorderSizePixel = 0,
			ClipsDescendants = true,
			[Roact.Ref] = if self.props.containerRef then self.props.containerRef else self.containerRef,
			[Roact.Change.AbsoluteSize] = self.onContainerSizeChange,
		}, {
			CloseButtonFrame = if not self.props.hideCloseButton
				then Roact.createElement("Frame", {
					BackgroundTransparency = 1,
					Size = getIconSizeUDim2(IconSize.Large),
					AnchorPoint = Vector2.new(0, 0.5),
					Position = UDim2.new(0, 22, 0, yOffset2),
					ZIndex = 2,
					[React.Tag] = if FFlagLuaAppAddTestIdsForArrow then getTestId("details-close-button") else nil,
				}, {
					CloseButton = Roact.createElement(IconButton, {
						size = UDim2.fromScale(1, 1),
						icon = v and Images["icons/navigation/pushBack"] or Images["icons/navigation/close"],
						iconColor3 = p.Theme.UIEmphasis.Color,
						iconSize = IconSize.Medium,
						onActivated = self.props.onClose,
						showBackground = self.state.showStickyActionTopBar == false,
						backgroundColor = p.Theme.BackgroundUIDefault,
					}),
				})
				else nil,

			BackgroundDetailsFrame = Roact.createElement("Frame", {
				BackgroundColor3 = theme.BackgroundMuted.Color,
				BackgroundTransparency = theme.BackgroundMuted.Transparency,
				Size = if self.props.backgroundFrameSize then self.props.backgroundFrameSize else UDim2.fromScale(1, 1),
				AnchorPoint = Vector2.new(0.5, 0),
				Position = UDim2.fromScale(0.5, 0),
				[Roact.Change.AbsoluteSize] = self.onBackgroundComponentFrameSizeChange,
			}, {
				GradientPlaceholder = flag and Roact.createElement("UIGradient", bannerPlaceholderGradient) or nil,

				UIAspectRatioConstraint = if flag or self.props.disableBackgroundAspectRatio
					then nil
					else Roact.createElement("UIAspectRatioConstraint", { AspectRatio = 16 / 9 }),
				BackgroundImage = flag == false and Roact.createElement(LoadableImage, {
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.new(0.5, 0, 0, backgroundComponentPosition),
					Size = FFlagLuaAppFixSDPLayout and self.props.backgroundImageSize
						or UDim2.new(0, containerSize.x, 1, 0),
					Image = self.props.bannerImageUrl,
					ScaleType = Enum.ScaleType.Crop,
					BackgroundTransparency = self.props.backgroundImageTransparency,
				}) or nil,
			}),
			StickyActionBarFrame = (self.state.showStickyActionTopBar or v and not self.props.disableStickyActionBar)
				and Roact.createElement("TextButton", {
					Text = "",
					AutoButtonColor = false,
					Size = UDim2.new(1, 0, 0, headerBarBackgroundHeight),
					BackgroundColor3 = theme.BackgroundUIDefault.Color,
					BackgroundTransparency = theme.BackgroundUIDefault.Transparency,
					BorderSizePixel = 0,
				}, {
					StickyActionBar = Roact.createElement(StickyActionBar, {
						actionBarProps = self.props.actionBarProps,
						actionBarWidth = self.props.actionBarWidth,
						infoProps = {
							icon = self.props.thumbnailImageUrl,
							title = self.props.titleText,
						},
					}),
				})
				or nil,

			ContentScrollingFrame = Roact.createElement(VerticalScrollView, {
				size = UDim2.fromScale(1, 1),
				canvasSizeY = UDim.new(1, 0),
				useAutomaticCanvasSize = true,
				scrollingEnabled = not self.props.disableScrollingForFocusNav and not v,
				[Roact.Change.CanvasPosition] = self.canvasPositionChange,
				scrollingFrameRef = self.scrollingFrameRef,
				isGamepadFocusable = false,
				selectable = false,
			}, {
				Layout = Roact.createElement("UIListLayout", {
					SortOrder = Enum.SortOrder.LayoutOrder,
					FillDirection = Enum.FillDirection.Vertical,
				}),
				Padding = Roact.createElement("Frame", {
					Size = UDim2.new(1, 0, 0, yOffset),
					BackgroundTransparency = 1,
					LayoutOrder = 1,
				}),
				MainView = Roact.createElement("Frame", {
					Size = UDim2.new(1, 0, 0, 0),
					BackgroundTransparency = 1,
					LayoutOrder = 2,
					AutomaticSize = Enum.AutomaticSize.Y,
				}, {
					Layout = Roact.createElement("UIListLayout", {
						SortOrder = Enum.SortOrder.LayoutOrder,
						FillDirection = Enum.FillDirection.Vertical,
					}),
					HeaderContainer = Roact.createElement("Frame", {
						Size = UDim2.new(1, 0, 0, headerBarBackgroundHeight),
						BackgroundTransparency = 1,
						LayoutOrder = 1,
					}, {
						DetailsPageHeader = Roact.createElement(DetailsPageHeader, {
							thumbnailImageUrl = self.props.thumbnailImageUrl,
							thumbnailAspectRatio = self.props.thumbnailAspectRatio,
							thumbnailHeight = thumbnailHeight,
							thumbnailShadowHeight = if FFlagLuaAppFixDetailsPageThumbnailRenderInPhone
								then self.props.thumbnailShadowHeight
								else nil,

							titleText = self.props.titleText,
							subTitleText = self.props.subTitleText,
							actionBarLabelText = self.props.actionBarLabelText,
							renderInfoContent = self.props.renderInfoContent,
							renderCustomHeader = self.props.renderCustomHeader,
							actionBarProps = if not self.state.showStickyActionTopBar and (self.props.disableStickyActionBar or not v)
								then self.props.actionBarProps
								else nil,

							actionBarWidth = self.props.actionBarWidth,
							actionBarHeight = self.props.actionBarHeight,

							headerBarBackgroundHeight = headerBarBackgroundHeight,
							sideMargin = sideMargin,
							maxContentWidth = self.props.maxContentWidth,

							deviceType = self.props.deviceType,
							gradientHeight = self.props.gradientHeight,
							renderActionBarLabelImpressionsDetector = self.props.renderActionBarLabelImpressionsDetector,
							scrollViewPositionChangedSignal = self.scrollViewPositionChangedSignal,
						}),
					}),
					BodyContainer = Roact.createElement("Frame", {
						Size = UDim2.fromScale(1, 0),
						LayoutOrder = 2,
						BackgroundColor3 = theme.BackgroundDefault.Color,
						BackgroundTransparency = theme.BackgroundDefault.Transparency,
						BorderSizePixel = 0,
						AutomaticSize = Enum.AutomaticSize.Y,
					}, {
						BodyContainerSafeArea = Roact.createElement("Frame", {
							Size = FFlagLuaAppFixSDPLayout and self.props.bodyContainerSafeAreaSize or UDim2.fromOffset(
								math.min(containerSize.x, containerSize.y * (16 / 9)),
								0
							),
							AnchorPoint = Vector2.new(0.5, 0),
							Position = UDim2.fromScale(0.5, 0),
							BackgroundTransparency = 1,
							AutomaticSize = Enum.AutomaticSize.Y,
						}, {
							DetailsPageBody = Roact.createElement(DetailsPageBody, {
								titleText = self.props.titleText,
								subTitleText = self.props.subTitleText,
								renderInfoContent = self.props.renderInfoContent,
								bodyClipsDescendants = self.props.bodyClipsDescendants,

								componentList = self.props.componentList,
								dualPanelBreakpoint = dualPanelBreakpoint,
								sideMargin = sideMargin,
								maxContentWidth = self.props.maxContentWidth,
								deviceType = self.props.deviceType,
								showPageDetails = isPhone and self.props.renderCustomHeader == nil,
								bottomPadding = 100,
							}),
						}),
					}),
				}),
				MobileActionViewPadding = actionBarProps and Roact.createElement("Frame", {
					Size = UDim2.new(1, 0, 0, 72),
					BackgroundTransparency = 1,
					LayoutOrder = 3,
				}),
			}),
			FullscreenFrame = v and Roact.createElement("TextButton", {
				Size = UDim2.new(1, 0, 1, -headerBarBackgroundHeight),
				Position = UDim2.fromOffset(0, headerBarBackgroundHeight),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				AutoButtonColor = false,
				ClipsDescendants = true,
				ZIndex = 2,
			}, { FullscreenContent = renderFullscreenContent() }) or nil,
			MobileActionBarFrame = actionBarProps and Roact.createElement("TextButton", {
				Text = "",
				AutoButtonColor = false,
				AnchorPoint = Vector2.new(0, 1),
				Position = UDim2.fromScale(0, 1),
				Size = UDim2.new(1, 0, 0, 72),
				BackgroundColor3 = theme.BackgroundDefault.Color,
				BackgroundTransparency = theme.BackgroundDefault.Transparency,
				BorderSizePixel = 0,
				ZIndex = 3,
			}, {
				GradientBar = Roact.createElement("Frame", {
					Size = UDim2.new(1, 0, 0, 24),
					BackgroundColor3 = theme.BackgroundDefault.Color,
					AnchorPoint = Vector2.new(0, 1),
					BorderSizePixel = 0,
					LayoutOrder = 1,
				}, {
					Gradient = Roact.createElement("UIGradient", {
						Rotation = 270,
						Transparency = NumberSequence.new({
							NumberSequenceKeypoint.new(0, 0.25),
							NumberSequenceKeypoint.new(1, 0.9999),
						}),
					}),
				}),
				ActionBar = Roact.createElement(ActionBar, {
					button = self.props.actionBarProps.button,
					icons = self.props.actionBarProps.icons,
				}),
			}),
		})
	end)
end

function DetailsPageTemplate:didMount()
	if self.containerRef.current then
		self.onContainerSizeChange(self.containerRef.current)
	end
end

function DetailsPageTemplate:didUpdate()
	local platformConfig = getPlatformConfig(self.props.deviceType)

	if self.scrolled == false and self.scrollingFrameRef.current then
		local startingOffsetPosition
		if self.props.startingOffsetPosition then
			startingOffsetPosition = self.props.startingOffsetPosition
		else
			startingOffsetPosition = platformConfig.startingOffsetPosition
		end

		local y = math.max(0, getHeaderPaddingHeight(self.props, self.state.backgroundHeight) - startingOffsetPosition) -- inferred equivalent call
		self.scrollingFrameRef.current.CanvasPosition = Vector2.new(0, y)
	end
end

return function(p)
	local ref = React.useRef(nil)
	useAnimateScrollViewToSelection(ref, 0.4)
	local foundationTokens = useTokens()
	local disableScrollingForFocusNav = useLastInputMode() ~= "Cursor"
	return React.createElement(
		DetailsPageTemplate,
		Cryo.Dictionary.join(p, {
			foundationTokens = foundationTokens,
			scrollingFrameRef = ref,
			disableScrollingForFocusNav = disableScrollingForFocusNav,
		})
	)
end