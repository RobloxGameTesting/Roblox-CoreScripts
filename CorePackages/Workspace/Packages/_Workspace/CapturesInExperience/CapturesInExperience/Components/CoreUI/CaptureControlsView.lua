local Package = script.Parent.Parent.Parent
local parent = Package.Parent

local CaptureService = game:GetService("CaptureService")

local React = require(parent.React)
local RoactUtils = require(parent.RoactUtils)
local Foundation = require(parent.Foundation)
local IXPServiceWrapper = require(parent.IXPServiceWrapper).IXPServiceWrapper
local Localization = require(parent.Localization)
local SocialStopwatch = require(parent.SocialStopwatch)

local Icon = Foundation.Icon
local IconName = Foundation.Enums.IconName
local IconSize = Foundation.Enums.IconSize
local Image = Foundation.Image
local PopoverAlign = Foundation.Enums.PopoverAlign
local PopoverSide = Foundation.Enums.PopoverSide
local Tooltip = Foundation.Tooltip
local View = Foundation.View

local GalleryButtonContent = require(Package.Components.CoreUI.GalleryButtonContent)
local VideoCaptureControl = require(Package.Components.CoreUI.VideoCaptureControl)
local VoiceChatIndicator = require(Package.Components.CoreUI.VoiceChatIndicator)

local CapturesContext = require(Package.Context.CapturesContext)
local CapturesPolicy = require(Package.App.CapturesPolicy)
local CarouselOpened = require(Package.Actions.CarouselOpened)
local Constants = require(Package.Constants)
local EventNames = require(Package.Analytics.EventNames)
local GetLatestCaptureStore = require(Package.Stores.GetLatestCaptureStore)
local TakeCapture = require(Package.Thunks.TakeCapture)

local findCaptureIndex = require(Package.Utils.findCaptureIndex)

local SnapDirection = require(Package.Enums.SnapDirection)

local useAnalytics = require(Package.Analytics.useAnalytics)
local useCallback = React.useCallback
local useCaptureControlsController = require(Package.Hooks.useCaptureControlsController)
local useDispatch = RoactUtils.Hooks.RoactRodux.useDispatch
local useEffect = React.useEffect
local useLocalization = Localization.Hooks.useLocalization
local usePlayShutterSound = require(Package.Hooks.usePlayShutterSound)
local useSelector = RoactUtils.Hooks.RoactRodux.useSelector
local useLatestCapture = require(Package.Hooks.useLatestCapture)
local useSystemMenuDetection = require(Package.Hooks.useSystemMenuDetection)
local useTokens = Foundation.Hooks.useTokens
local useTopbarInset = require(Package.Hooks.useTopbarInset)
local useScreenSize = require(parent.RobloxAppHooks).useScreenSize

local defineFastFlag = game:DefineFastFlag("DebugOverrideCaptureControlsVideoGuacPolicy", false)
local FStringSocialCaptureIXPLayer = require(parent.SharedFlags).FStringSocialCaptureIXPLayer
local FFlagKeepSideSheetOpenBesideMenu = require(parent.SharedFlags).FFlagKeepSideSheetOpenBesideMenu
local FFlagCapturesControlsUseBuilderIcons = require(Package.Flags.FFlagCapturesControlsUseBuilderIcons)
local FFlagCapturesControlsGalleryButton = require(Package.Flags.FFlagCapturesControlsGalleryButton)
local FFlagCapturesDragAreaExpandHorizontal = require(Package.Flags.FFlagCapturesDragAreaExpandHorizontal)
local FFlagCapturesDragAreaExpandVertical = require(Package.Flags.FFlagCapturesDragAreaExpandVertical)
local FFlagCapturesEntrypointDraggedEvent = require(Package.Flags.FFlagCapturesEntrypointDraggedEvent)

local tag = FFlagCapturesControlsGalleryButton and "size-1000-1000" or "size-1200-1200"
local frameCameraCenter =
	if FFlagCapturesControlsUseBuilderIcons then IconName.FrameCameraCenter else "icons/controls/screenCapture"

local large = if FFlagCapturesControlsUseBuilderIcons then IconSize.Large else nil

local dict = {
	[SnapDirection.Bottom] = PopoverSide.Top,
	[SnapDirection.Left] = PopoverSide.Right,
	[SnapDirection.Right] = PopoverSide.Left,
	[SnapDirection.Top] = PopoverSide.Bottom,
}

local function fn(p)
	local analytics = useAnalytics()
	local dispatch = useDispatch()
	local localization = useLocalization({
		captureScreenshot = "Feature.Captures.Title.CaptureScreenshotTooltip",
		gallery = FFlagCapturesControlsGalleryButton and "Feature.Captures.Title.Gallery" or nil,
	})
	local tokens = useTokens()

	local openGallery =
		if FFlagCapturesControlsGalleryButton then React.useContext(CapturesContext).openGallery else nil

	local systemMenuDetection = if FFlagCapturesControlsGalleryButton then useSystemMenuDetection() else false
	local latestCapture = if FFlagCapturesControlsGalleryButton then useLatestCapture() else nil

	local v = if FFlagCapturesControlsGalleryButton
		then useSelector(function(byRoduxKey)
			return byRoduxKey[Constants.RoduxKey].Captures
		end)
		else nil

	local topbarInset = useTopbarInset()

	local result = useSelector(function(byRoduxKey)
		return byRoduxKey[Constants.RoduxKey].IsActive
	end)

	local result2 = useSelector(function(byRoduxKey)
		return byRoduxKey[Constants.RoduxKey].IsVideoCaptureActive.status
	end)

	useEffect(function()
		if result then
			IXPServiceWrapper:LogFlagLinkedUserLayerExposure(FStringSocialCaptureIXPLayer)
		end
	end, { result })

	local playShutterSound = usePlayShutterSound()

	local vector2 = React.useMemo(function()
		return Vector2.new(
			topbarInset.Min.X
				- tokens.Padding.Small
				+ (if FFlagCapturesDragAreaExpandHorizontal then tokens.Padding.Large else 0),
			topbarInset.Height - tokens.Padding.XSmall - tokens.Padding.XXSmall
		)
	end, { topbarInset, tokens })

	local screenSize = if FFlagCapturesDragAreaExpandVertical then useScreenSize() else nil

	local v2 = if FFlagCapturesDragAreaExpandVertical
		then React.useMemo(function()
			if screenSize == nil or topbarInset.Max.X >= screenSize.X then
				return nil
			end

			return topbarInset.Max.X
				+ tokens.Padding.Small
				- tokens.Padding.Large
				- (FFlagCapturesDragAreaExpandHorizontal and 0 or tokens.Padding.Large)
		end, { topbarInset, tokens, screenSize })
		else nil

	local v3 = if FFlagCapturesEntrypointDraggedEvent
		then React.useCallback(function()
			analytics.fireEvent(EventNames.CapturesEntrypointDragged)
		end, { analytics.fireEvent })
		else nil

	local captureControlsController = useCaptureControlsController(result, vector2, v2, v3)

	local dragContainerRef = captureControlsController.dragContainerRef
	local dragDetectorRef = captureControlsController.dragDetectorRef
	local dragItemAnchorPointBinding = captureControlsController.dragItemAnchorPointBinding
	local dragItemPositionBinding = captureControlsController.dragItemPositionBinding
	local dragItemRef = captureControlsController.dragItemRef
	local isItemHorizontal = captureControlsController.isItemHorizontal
	local screenshotButtonRef = captureControlsController.screenshotButtonRef
	local snapDirection = captureControlsController.snapDirection

	useEffect(function()
		if result then
			analytics.fireEvent(EventNames.CapturesEntrypointViewed)
		end
	end, { result })

	local onActivated = useCallback(function()
		if not SocialStopwatch.Stopwatch.get(SocialStopwatch.Events.CaptureTaken) then
			SocialStopwatch.Stopwatch.start(SocialStopwatch.Events.CaptureTaken)
		end

		analytics.fireEvent(EventNames.CapturesEntrypointActivated)

		playShutterSound()
		dispatch(TakeCapture())
	end, { playShutterSound })

	local onActivated2 = if FFlagCapturesControlsGalleryButton
		then useCallback(function()
			local latestCaptureFilePath = GetLatestCaptureStore(false).getLatestCaptureFilePath(false)
			analytics.fireEvent(EventNames.CapturesControlsGalleryButtonClicked, {
				galleryButtonContent = latestCapture and "Thumbnail" or "Icon",
			})

			local gallery = openGallery()
			if not gallery or latestCapture == nil or v == nil then
				return
			end

			local captureIndex = findCaptureIndex(v, latestCapture, latestCaptureFilePath)
			if captureIndex then
				analytics.fireEvent(EventNames.CapturesCarouselOpened)
				dispatch(CarouselOpened(captureIndex))
			end
		end, { openGallery, latestCapture, v, analytics.fireEvent, dispatch })
		else nil

	local galleryButtonContent
	if FFlagCapturesControlsGalleryButton then
		galleryButtonContent = React.createElement(GalleryButtonContent, {
			latestCapture = latestCapture,
		})
	end

	return React.createElement(View, {
		Position = UDim2.fromOffset(0, -topbarInset.Height),
		Size = UDim2.new(1, 0, 1, topbarInset.Height),
		Visible = if FFlagKeepSideSheetOpenBesideMenu and p.isHidden and not result2 then false else nil,

		tag = if FFlagCapturesDragAreaExpandHorizontal
			then { ["padding-y-medium"] = true }
			else "padding-x-large padding-y-medium",

		ZIndex = Constants.ZIndex.Entrypoint,
	}, {
		PaddedContainer = React.createElement(View, {
			ref = dragContainerRef,
			tag = "anchor-center-center position-center-center size-full",
		}, {
			CaptureControls = if result
				then React.createElement(View, {
					AnchorPoint = dragItemAnchorPointBinding:map(function(vector)
						return Vector2.new(vector.x, vector.y)
					end),
					onActivated = function() end,
					Position = dragItemPositionBinding:map(function(value)
						return UDim2.fromOffset(value.xOffset, value.yOffset)
					end),
					ref = dragItemRef,
					stateLayer = { affordance = Foundation.Enums.StateLayerAffordance.None },
					tag = {
						["row auto-x padding-x-small padding-y-xsmall size-0-1100"] = isItemHorizontal,
						["col auto-y padding-y-small padding-x-xsmall size-1100-0"] = not isItemHorizontal,
						["align-x-center align-y-center bg-over-media-0 flex-evenly radius-circle"] = true,
					},
				}, {
					DragDetector = React.createElement("UIDragDetector", {
						DragStyle = Enum.UIDragDetectorDragStyle.Scriptable,
						BoundingUI = dragContainerRef,
						ref = dragDetectorRef,
						ResponseStyle = Enum.UIDragDetectorResponseStyle.CustomOffset,
					}),

					VideoCaptureControl = if p.hasVideoCaptureCapability
						then React.createElement(VideoCaptureControl, {
							layoutOrder = 1,
							popoverSide = dict[snapDirection],
						})
						else nil,

					ScreenshotCTA = if not result2
						then React.createElement(View, {
							LayoutOrder = 2,
							tag = {
								[tag] = true,
								["anchor-center-center auto-xy clip position-center-center radius-circle"] = true,
							},
							onActivated = onActivated,
							ref = screenshotButtonRef,
						}, {
							ScreenshotIconWithTooltip = React.createElement(
								Tooltip,
								{
									align = PopoverAlign.Center,
									side = dict[snapDirection],
									title = localization.captureScreenshot,
								},
								React.createElement(View, { tag = tag }, {
									React.createElement(Icon, {
										AnchorPoint = Vector2.new(0.5, 0.5),
										Position = UDim2.fromScale(0.5, 0.5),
										name = frameCameraCenter,
										size = large,
										style = tokens.Color.Content.Emphasis,
									}),
								})
							),
						})
						else nil,

					GalleryCTA = if FFlagCapturesControlsGalleryButton and openGallery and not result2
						then React.createElement(View, {
							LayoutOrder = 3,
							tag = "position-center-center anchor-center-center size-1000-1000 auto-xy radius-circle clip",
							testId = "--social-captures-controls-gallery-button",
							onActivated = onActivated2,
						}, {
							GalleryButtonContent = galleryButtonContent,
							GalleryTooltip = if not systemMenuDetection
								then React.createElement(
									Tooltip,
									{
										align = PopoverAlign.Center,
										side = dict[snapDirection],
										title = localization.gallery,
									},
									React.createElement(View, { tag = "size-1000-1000" })
								)
								else nil,
						})
						else nil,

					VoiceChatIndicator = if result2
						then React.createElement(VoiceChatIndicator, {
							layoutOrder = if FFlagCapturesControlsGalleryButton then 4 else 3,
							popoverSide = dict[snapDirection],
						})
						else nil,

					DragAffordance = React.createElement(View, {
						LayoutOrder = if FFlagCapturesControlsGalleryButton then 5 else 4,
						tag = "anchor-center-center auto-xy padding-xxsmall position-center-center",
					}, {
						DragAffordanceIcon = if FFlagCapturesControlsUseBuilderIcons
							then React.createElement(Icon, {
								name = IconName.SixDotsTwoColumnGrid,
								Rotation = if isItemHorizontal then 0 else 90,
								style = tokens.Color.Content.Muted,
								tag = "position-center-center anchor-center-center",
							})
							else React.createElement(Image, {
								Image = "component_assets/dragger_small",
								Rotation = if isItemHorizontal then 90 else 0,
								tag = "anchor-center-center content-muted position-center-center size-600-400",
							}),
					}),
				})
				else nil,
		}),
	})
end

fn = CapturesPolicy.connect(function(p)
	return {
		hasVideoCaptureCapability = p.hasVideoCaptureCapability() and CaptureService:CanCaptureVideo() or defineFastFlag,
	}
end)(fn)

return fn