local Package = script.Parent.Parent.Parent
local parent = Package.Parent

local ContextActionService = game:GetService("ContextActionService")
local LocalizationService = game:GetService("LocalizationService")

local AppCommonLib = require(parent.AppCommonLib)
local IXPServiceWrapper = require(parent.IXPServiceWrapper).IXPServiceWrapper
local React = require(parent.React)
local RoactUtils = require(parent.RoactUtils)
local RobloxAppHooks = require(parent.RobloxAppHooks)
local UIBlox = require(parent.UIBlox)
local Foundation = require(parent.Foundation)
local normalizeFontFace = Foundation.Utility.normalizeFontFace

local Images = UIBlox.App.ImageSet.Images
local ImageSetButton = UIBlox.Core.ImageSet.ImageSetButton
local Signal = AppCommonLib.Signal
local useStyle = UIBlox.Core.Style.useStyle

local useCallback = React.useCallback
local useDispatch = RoactUtils.Hooks.RoactRodux.useDispatch
local useEffect = React.useEffect
local useEffectOnce = RoactUtils.Hooks.useEffectOnce
local useRef = React.useRef
local useScreenSize = RobloxAppHooks.useScreenSize
local useSelector = RoactUtils.Hooks.RoactRodux.useSelector
local useState = React.useState

local CapturesCarousel = require(Package.Components.CapturesCarousel.CapturesCarousel)
local CapturesToastType = require(Package.Enums.CapturesToastType)
local CarouselClosed = require(Package.Actions.CarouselClosed)
local CarouselCTAContainer = require(Package.Components.CapturesCarousel.CarouselCTAContainer)
local Constants = require(Package.Constants)
local DeleteCapture = require(Package.Thunks.DeleteCapture)
local DeleteWarningModal = require(Package.Components.Common.DeleteWarningModal)
local EventNames = require(Package.Analytics.EventNames)
local getTimestampFromCapture = require(Package.Utils.getTimestampFromCapture)
local PermissionModal = require(Package.Components.Common.PermissionModal)
local ToastContainer = require(Package.Components.Common.ToastContainer)
local ToastTriggered = require(Package.Actions.ToastTriggered)
local Types = require(Package.Types)
local useAnalytics = require(Package.Analytics.useAnalytics)

local FFlagUseMediaPlayerInCarousel = require(parent.SharedFlags).FFlagUseMediaPlayerInCarousel
local FFlagCapturesCarouselMomentsButton = require(Package.Flags.FFlagCapturesCarouselMomentsButton)
local FStringSocialCaptureTakenIXPLayer = require(parent.SharedFlags).FStringSocialCaptureTakenIXPLayer

local udim = UDim2.fromOffset(32, 32)

local function getTitle(p): string
	local timestamp = getTimestampFromCapture(p)
	if not timestamp then
		return ""
	end

	assert(typeof(timestamp) == "number", "Expected timestamp to be a number")
	local dateTime = DateTime.fromUnixTimestampMillis(timestamp)

	local robloxLocaleId = LocalizationService.RobloxLocaleId
	local formattedLocalTime = dateTime:FormatLocalTime("L", robloxLocaleId)
	local formattedLocalTime2 = dateTime:FormatLocalTime("LT", robloxLocaleId)

	return `{formattedLocalTime} {formattedLocalTime2}`
end

local function CarouselScreen(_)
	local analytics = useAnalytics()
	local dispatch = useDispatch()
	local style = useStyle()

	local result = useSelector(function(byRoduxKey)
		return byRoduxKey[Constants.RoduxKey].Captures
	end)

	local result2 = useSelector(function(byRoduxKey)
		return byRoduxKey[Constants.RoduxKey].Carousel.IsOpen
	end)

	local result3 = useSelector(function(byRoduxKey)
		return byRoduxKey[Constants.RoduxKey].Carousel.SelectedCaptureIndex
	end)

	local result4 = useSelector(function(byRoduxKey)
		return byRoduxKey[Constants.RoduxKey].Carousel.IsDeleteWarningModalOpen
	end)

	local v = if FFlagCapturesCarouselMomentsButton
		then useSelector(function(byRoduxKey)
			return byRoduxKey[Constants.RoduxKey].MomentsCreationFlow.IsOpen
		end)
		else false

	local ref = useRef(Signal.new())
	local isDisabled, setIsDisabled = useState(false)
	local visible, setVisible = useState(false)
	local screenSize = useScreenSize()

	useEffectOnce(function()
		IXPServiceWrapper:LogUserLayerExposure(FStringSocialCaptureTakenIXPLayer)
	end, result2)

	useEffect(function()
		dispatch(ToastTriggered(CapturesToastType.None))
	end, { result2 })

	local callback = useCallback(function()
		setIsDisabled(false)
		analytics.fireEvent(EventNames.CapturesCarouselClosed)
		dispatch(CarouselClosed())
	end, {})

	local callback2 = useCallback(function()
		setIsDisabled(false)
		analytics.fireEvent(EventNames.CapturesCarouselClosedByKeyboard)
		dispatch(CarouselClosed())
	end, {})

	local openPermissionModal = useCallback(function()
		setVisible(true)
	end, {})

	local closeModal = useCallback(function()
		setVisible(false)
	end, {})

	local deleteItem = useCallback(function()
		setIsDisabled(true)

		local entry = result[result3]
		local function fn()
			dispatch(DeleteCapture(entry))
			setIsDisabled(false)
		end

		ref.current:fire(fn)
	end, { result, result3 })

	local v2 = if FFlagCapturesCarouselMomentsButton then v else nil
	useEffect(function()
		if not result2 or result4 then
			return
		end

		ContextActionService:BindCoreAction(
			"CapturesCarouselCloseShortcutAction",
			function(_, userInputState)
				if v2 then
					return
				end

				if userInputState == Enum.UserInputState.End then
					callback2()
				end
			end,
			false,
			Enum.KeyCode.Escape
		)

		return function()
			ContextActionService:UnbindCoreAction("CapturesCarouselCloseShortcutAction")
		end
	end, { result2, result4, callback2, v2 })

	if not result2 then
		return nil
	end

	local maxHeight = screenSize.Y - 32 - 40 - 8 - 16 - 16

	local entry = result[result3]
	local title = getTitle(entry)

	return React.createElement("Frame", {
		Active = true,
		BackgroundColor3 = style.Theme.BackgroundContrast.Color,
		BackgroundTransparency = style.Theme.BackgroundContrast.Transparency,
		BorderSizePixel = 0,
		Position = UDim2.fromOffset(0, 0),
		Size = UDim2.fromScale(1, 1),
	}, {
		CarouselContainer = React.createElement("Frame", {
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1),
		}, {
			UIListLayout = React.createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Vertical,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				Padding = UDim.new(0, 8),
				SortOrder = Enum.SortOrder.LayoutOrder,
				VerticalAlignment = Enum.VerticalAlignment.Center,
			}),

			Padding = React.createElement("UIPadding", {
				PaddingBottom = UDim.new(0, 16),
				PaddingTop = UDim.new(0, 8),
			}),

			TitleFrame = React.createElement("Frame", {
				BackgroundTransparency = 1,
				LayoutOrder = 1,
				Size = UDim2.new(1, 0, 0, 32),
				ZIndex = if FFlagUseMediaPlayerInCarousel then 1 else 2,
			}, {
				CloseButton = React.createElement(ImageSetButton, {
					AnchorPoint = Vector2.new(0, 0.5),
					BackgroundTransparency = 1,
					Image = Images["icons/navigation/close"],
					ImageColor3 = style.Theme.IconEmphasis.Color,
					ImageTransparency = style.Theme.IconEmphasis.Transparency,
					Position = UDim2.new(0, 42, 0.5, 0),
					Size = udim,
					[React.Event.Activated] = callback,
				}),

				DropShadow = React.createElement("TextLabel", {
					AnchorPoint = Vector2.new(0.5, 0.5),
					AutomaticSize = Enum.AutomaticSize.X,
					BackgroundTransparency = 1,
					FontFace = normalizeFontFace(style.Tokens.Typography.TitleLarge.Font),
					LayoutOrder = 1,
					Position = UDim2.new(0.5, 0, 0.5, 2),
					Size = UDim2.fromScale(0, 1),
					Text = title,
					TextColor3 = style.Theme.DropShadow.Color,
					TextSize = style.Font.BaseSize * style.Font.Header2.RelativeSize,
					TextTransparency = style.Theme.DropShadow.Transparency,
					TextXAlignment = Enum.TextXAlignment.Center,
					TextYAlignment = Enum.TextYAlignment.Center,
					ZIndex = 1,
				}, {
					UIStroke = React.createElement("UIStroke", {
						ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual,
						Color = style.Theme.DropShadow.Color,
						LineJoinMode = Enum.LineJoinMode.Round,
						Thickness = 1,
						Transparency = style.Theme.DropShadow.Transparency,
					}),
				}),

				Title = React.createElement("TextLabel", {
					AnchorPoint = Vector2.new(0.5, 0.5),
					AutomaticSize = Enum.AutomaticSize.X,
					BackgroundTransparency = 1,
					FontFace = normalizeFontFace(style.Tokens.Typography.TitleLarge.Font),
					LayoutOrder = 1,
					Position = UDim2.fromScale(0.5, 0.5),
					Size = UDim2.fromScale(0, 1),
					Text = title,
					TextColor3 = style.Theme.TextEmphasis.Color,
					TextSize = style.Font.BaseSize * style.Font.Header2.RelativeSize,
					TextXAlignment = Enum.TextXAlignment.Center,
					TextYAlignment = Enum.TextYAlignment.Center,
					ZIndex = 2,
				}),
			}),

			CapturesCarousel = React.createElement(CapturesCarousel, {
				deleteItemSignal = ref.current,
				isDisabled = if FFlagCapturesCarouselMomentsButton then isDisabled or v else isDisabled,

				isPlaybackPaused = if FFlagCapturesCarouselMomentsButton then v else nil,
				LayoutOrder = 2,
				maxHeight = maxHeight,
				ZIndex = if FFlagUseMediaPlayerInCarousel then 2 else 1,
			}),

			CTAContainer = React.createElement(CarouselCTAContainer, {
				deleteItem = deleteItem,
				height = 40,
				isDisabled = isDisabled or result4,
				LayoutOrder = 3,
				openPermissionModal = openPermissionModal,
				ZIndex = if FFlagUseMediaPlayerInCarousel then 1 else 2,
			}),
		}),

		DeleteWarningModal = React.createElement(DeleteWarningModal, {
			deleteItem = deleteItem,
			zIndex = 3,
		}),

		PermissionModal = React.createElement(PermissionModal, {
			closeModal = closeModal,
			visible = visible,
			zIndex = 3,
		}),

		ToastsFrame = React.createElement("Frame", {
			Active = false,
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1),
			ZIndex = Constants.ZIndex.Toasts,
		}, {
			ToastContainer = React.createElement(ToastContainer),
		}),
	})
end

return CarouselScreen