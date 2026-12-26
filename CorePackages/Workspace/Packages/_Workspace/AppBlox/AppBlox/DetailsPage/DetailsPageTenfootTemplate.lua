local AppBlox = script:FindFirstAncestor("AppBlox")
local parent = AppBlox.Parent
local Cryo = require(parent.Cryo)
local VirtualizedList = require(parent.VirtualizedList)
local AnimatedFlatList = VirtualizedList.AnimatedFlatList

local DetailsPageHeader = require(script.Parent.DetailsPageHeader)
local getPlatformConfig = require(script.Parent.getPlatformConfig)
local useDetailsPageRenderItems = require(script.Parent.Hooks.useDetailsPageRenderItems)
local useAnimateFullscreen = require(script.Parent.Hooks.useAnimateFullscreen)
local DetailsPageRenderItem = require(script.Parent.DetailsPageRenderItem)
local Display = require(parent.Display)
local useSignalState = require(parent.SignalsReact).useSignalState
local FullscreenFrame = require(AppBlox.FullscreenFrame)
local AppCommonLib = require(parent.AppCommonLib)
local Signal = AppCommonLib.Signal

local UIBlox = require(parent.UIBlox)
local Overlay = UIBlox.App.Dialog.Overlay
local LoadableImage = UIBlox.App.Loading.LoadableImage

local RobloxAppEnums = require(parent.RobloxAppEnums)

local ReactOtter = require(parent.ReactOtter)

local Types = require(script.Parent.Types)

local React = require(parent.React)

local FFlagLuaAppEdpConsoleMediaGalleryVideo = require(parent.SharedFlags).FFlagLuaAppEdpConsoleMediaGalleryVideo

local vector2 = Vector2.new(96, 144)

local v = {
	animationConfig = { dampingRatio = 1, frequency = 3 },
	itemPadding = 36,

	safeAreaSize = vector2,
	trailingWhitespace = 3000,
}

local function DetailsPageTenfootTemplate(props)
	local v2 = v
	if props.tokens then
		v2 = Cryo.Dictionary.join(v2, props.tokens)
	end

	local showGradient, setShowGradient = React.useState(true)

	local platformConfig = React.useMemo(function()
		return getPlatformConfig(props.deviceType)
	end, { props.deviceType })

	local ref = React.useRef(nil)
	local state, setState = React.useState(Vector2.new(0, 0))
	local callback = React.useCallback(function(guiObject)
		setState(guiObject.AbsoluteSize)
	end, {})
	React.useEffect(function()
		if ref.current then
			setState(ref.current.AbsoluteSize)
		end
	end, {})

	local thumbnailHeight = if props.thumbnailHeight then props.thumbnailHeight else platformConfig.thumbnailHeight
	local headerBarBackgroundHeight = if props.headerBarBackgroundHeight ~= nil
		then props.headerBarBackgroundHeight
		else platformConfig.headerBarBackgroundHeight
	local sideMargin = if props.sideMargin then props.sideMargin else platformConfig.sideMargin

	local signal = React.useMemo(function()
		return Signal.new()
	end, {})

	local isFullscreen = props.isFullscreen ~= nil and props.isFullscreen
	local renderFullscreenContent = props.renderFullscreenContent

	local animateFullscreen, groupTransparency = useAnimateFullscreen(
		isFullscreen,
		renderFullscreenContent,
		v2.animationConfig
	)

	local element = React.useMemo(
		function()
			return React.createElement(DetailsPageHeader, {
				thumbnailImageUrl = props.thumbnailImageUrl,
				thumbnailAspectRatio = props.thumbnailAspectRatio,
				thumbnailHeight = thumbnailHeight,
				titleText = props.titleText,
				subTitleText = props.subTitleText,
				actionBarLabelText = props.actionBarLabelText,
				renderActionBarLabelImpressionsDetector = props.renderActionBarLabelImpressionsDetector,
				scrollViewPositionChangedSignal = signal,
				renderInfoContent = props.renderInfoContent,
				actionBarProps = props.actionBarProps,
				sideMargin = sideMargin,
				headerBarBackgroundHeight = headerBarBackgroundHeight,
				deviceType = props.deviceType,
				thumbnailShadowHeight = v2.thumbnailShadowHeight,
				gradientHeight = v2.headerGradientHeight,
				actionBarHeight = v2.actionBarHeight,
				actionBarWidth = props.actionBarWidth or v2.actionBarWidth,
				itemPadding = v2.thumbnailMargin,
				bottomMargin = v2.headerBottomMargin,
			})
		end,
		{
			props.thumbnailImageUrl,
			props.thumbnailAspectRatio,
			thumbnailHeight,
			props.titleText,
			props.subTitleText,
			props.actionBarLabelText,
			props.renderInfoContent,
			props.actionBarProps,
			sideMargin,
			headerBarBackgroundHeight,
			props.deviceType,
			v2.thumbnailShadowHeight,
			v2.headerGradientHeight,
			v2.thumbnailMargin,
			v2.headerBottomMargin,
			v2.actionBarHeight,
			v2.actionBarWidth,
			props.actionBarWidth,
			props.renderActionBarLabelImpressionsDetector,
			signal,
		}
	)

	local detailsPageRenderItems = useDetailsPageRenderItems(props.componentList, element, state, v2.safeAreaSize)

	local renderItem = React.useCallback(function(p)
		return React.createElement(DetailsPageRenderItem, {
			item = p.item,
			itemPadding = v2.itemPadding,
			safeArea = v2.safeAreaSize,
		})
	end, { v2.itemPadding, v2.safeAreaSize })

	local itemSeparatorComponent = React.useCallback(function()
		return React.createElement("Frame", {
			Size = UDim2.new(1, 0, 0, v2.itemPadding),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
		})
	end, { v2.itemPadding })

	local onSelectedIndexChanged = React.useCallback(
		function(key)
			signal:fire()
			local detailsPageRenderItem = detailsPageRenderItems[key]
			if detailsPageRenderItem.showCornerGradient == false then
				setShowGradient(false)
			else
				setShowGradient(true)
			end
		end,
		{
			detailsPageRenderItems,
			signal,
		}
	)

	local signalState = useSignalState(Display.GetDisplayStore().getDeviceSafePadding)

	return React.createElement(FullscreenFrame, {
		[React.Change.AbsoluteSize] = callback,
		BackgroundTransparency = 1,
		ref = ref,
	}, {
		BackgroundImage = React.createElement("Frame", {
			ZIndex = 1,
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
		}, {
			BackgroundImage = if FFlagLuaAppEdpConsoleMediaGalleryVideo
				then nil
				else React.createElement(LoadableImage, {
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.fromScale(0.5, 0.5),
					Size = UDim2.new(1, 0, 1, 0),
					Image = props.bannerImageUrl,
					ScaleType = Enum.ScaleType.Crop,
				}),
			BackgroundContent = if FFlagLuaAppEdpConsoleMediaGalleryVideo
				then (if props.backgroundContentOverride then props.backgroundContentOverride else React.createElement(LoadableImage, {
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.fromScale(0.5, 0.5),
					Size = UDim2.new(1, 0, 1, 0),
					Image = props.bannerImageUrl,
					ScaleType = Enum.ScaleType.Crop,
				}))
				else nil,
		}),

		Overlay = React.createElement(Overlay, {
			ZIndex = 2,
			showGradient = showGradient,
			gradientDirection = "topRight",
		}),
		Content = React.createElement(AnimatedFlatList, {
			onSelectedIndexChanged = onSelectedIndexChanged,
			animated = true,
			initialNumToRender = #detailsPageRenderItems,
			data = detailsPageRenderItems,
			renderItem = renderItem,
			ItemSeparatorComponent = itemSeparatorComponent,
			ListFooterComponent = React.createElement("Frame", {
				Size = UDim2.new(1, 0, 0, v2.trailingWhitespace),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
			}),
			ListHeaderComponent = React.createElement("Frame", {
				Size = UDim2.new(1, 0, 0, v2.safeAreaSize.Y),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
			}),
			viewOffset = v2.safeAreaSize.Y,
			contentContainerStyle = { BackgroundTransparency = 1 },
			style = {
				Position = UDim2.fromOffset(0, -signalState.top),
				Size = UDim2.new(1, 0, 1, signalState.top + signalState.bottom),
				BackgroundTransparency = 1,
				ScrollBarThickness = 0,
				ScrollingEnabled = true,
				Selectable = false,
				VerticalScrollBarInset = Enum.ScrollBarInset.None,
				ZIndex = 3,
			},
			animationConfig = v2.animationConfig,
			UNSTABLE_forceSiblingLayoutUpdate = true,
			overrideAutomaticCanvasSize = false,
			isSequentiallySelectable = true,
		}),
		Fullscreen = React.createElement("CanvasGroup", {
			Size = UDim2.fromScale(1, 1),
			GroupTransparency = groupTransparency,
			BorderSizePixel = 0,
			ZIndex = 4,
		}, {
			FullscreenContent = if animateFullscreen then renderFullscreenContent() else nil,
		}),
	})
end

return DetailsPageTenfootTemplate