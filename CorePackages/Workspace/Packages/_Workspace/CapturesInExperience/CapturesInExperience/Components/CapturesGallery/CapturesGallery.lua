local Package = script.Parent.Parent.Parent
local parent = Package.Parent

local CapturesCommon = require(parent.CapturesCommon)
local Localization = require(parent.Localization)
local React = require(parent.React)
local RoactUtils = require(parent.RoactUtils)
local UIBlox = require(parent.UIBlox)
local Foundation = require(parent.Foundation)
local normalizeFontFace = Foundation.Utility.normalizeFontFace

local useAnalytics = require(Package.Analytics.useAnalytics)
local useDispatch = RoactUtils.Hooks.RoactRodux.useDispatch
local useLocalization = Localization.Hooks.useLocalization
local useSelector = RoactUtils.Hooks.RoactRodux.useSelector
local useStyle = UIBlox.Core.Style.useStyle
local useSystemMenuDetection = require(Package.Hooks.useSystemMenuDetection)

local CaptureGridView = CapturesCommon.Components.CaptureGridView
local CaptureItem = CapturesCommon.Components.CaptureItem
local CarouselOpened = require(Package.Actions.CarouselOpened)
local Constants = require(Package.Constants)
local EventNames = require(Package.Analytics.EventNames)
local GalleryActionContainer = require(Package.Components.CapturesGallery.GalleryActionContainer)
local GalleryGridView = require(Package.Components.CapturesGallery.GalleryGridView)

local FFlagUseCaptureCommonComponents = require(Package.Flags.FFlagUseCaptureCommonComponents)

local FFlagCapturesGalleryDespawnOnMenuClose = require(Package.Flags.FFlagCapturesGalleryDespawnOnMenuClose)

local function CapturesGallery(guiObject)
	local analytics = useAnalytics()
	local dispatch = useDispatch()
	local style = useStyle()
	local systemMenuDetection = useSystemMenuDetection()

	local captures = useSelector(function(byRoduxKey)
		return byRoduxKey[Constants.RoduxKey].Captures
	end)

	local flag = next(captures) == nil

	local localization = useLocalization({
		nothingHereYet = "Feature.Captures.Label.NothingHereYet",
		title = "Feature.Captures.Title.Gallery",
	})

	local callback = React.useCallback(function(p)
		return function()
			analytics.fireEvent(EventNames.CapturesCarouselOpened)
			dispatch(CarouselOpened(p))
		end
	end, {})

	local size = guiObject.Size or UDim2.fromScale(1, 1)

	local color = style.Theme.BackgroundDefault.Color
	local transparency = style.Theme.BackgroundDefault.Transparency

	local textMutedColor = style.Theme.TextMuted.Color
	local textSize = style.Font.BaseSize * style.Font.CaptionBody.RelativeSize
	local textMutedTransparency = style.Theme.TextMuted.Transparency

	local v
	if FFlagCapturesGalleryDespawnOnMenuClose then
		v = systemMenuDetection and not flag
	else
		v = not flag
	end

	return React.createElement("Frame", {
		BackgroundColor3 = color,
		BackgroundTransparency = transparency,
		BorderSizePixel = 0,
		LayoutOrder = guiObject.LayoutOrder,
		Size = size,
	}, {
		UICorner = React.createElement("UICorner", { CornerRadius = UDim.new(0, 8) }),

		Layout = React.createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Vertical,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			Padding = UDim.new(0, 12),
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Top,
		}),

		NothingHereYet = flag and React.createElement("TextLabel", {
			BackgroundTransparency = 1,
			FontFace = normalizeFontFace(style.Tokens.Typography.BodySmall.Font),
			Size = UDim2.new(1, -12, 1, 12),
			Text = localization.nothingHereYet,
			TextColor3 = textMutedColor,
			TextSize = textSize,
			TextTransparency = textMutedTransparency,
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Center,
		}, {
			MaxSize = React.createElement("UISizeConstraint", {
				MaxSize = Vector2.new(312, math.huge),
			}),
		}),

		GalleryGridView = if v
			then (if FFlagUseCaptureCommonComponents then React.createElement(CaptureGridView, {
				captures = captures,
				header = React.createElement(GalleryActionContainer, {
					isDisabled = false,
					itemCount = #captures,
					LayoutOrder = 1,
				}),
				renderItem = function(capture, p)
					return React.createElement(CaptureItem, {
						capture = capture,
						onActivated = callback(p),
					})
				end,
				shouldShowShowMoreButton = true,
			}) else React.createElement(GalleryGridView, {
				captures = captures,
				Size = UDim2.new(1, -12, 1, -12),
			}))
			else nil,
	})
end

return CapturesGallery