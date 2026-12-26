local Package = script.Parent.Parent.Parent
local parent = Package.Parent

local CoreGui = game:GetService("CoreGui")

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

local IconButton = UIBlox.App.Button.IconButton
local IconSize = UIBlox.App.ImageSet.Enum.IconSize
local Images = UIBlox.App.ImageSet.Images
local ImageSetLabel = UIBlox.Core.ImageSet.ImageSetLabel
local Interactable = UIBlox.Core.Control.Interactable
local TooltipOrientation = UIBlox.App.Dialog.Enum.TooltipOrientation
local useStyle = UIBlox.Core.Style.useStyle
local withTooltip = UIBlox.App.Dialog.TooltipV2.withTooltip

local CaptureManagerOpened = require(Package.Actions.CaptureManagerOpened)
local CapturesPolicy = require(Package.App.CapturesPolicy)
local Constants = require(Package.Constants)
local EventNames = require(Package.Analytics.EventNames)
local getCaptureStorageUsage = require(Package.Utils.getCaptureStorageUsage)
local usePingLazyRenderResizing = require(Package.Hooks.usePingLazyRenderResizing)

local function fn(props)
	local analytics = useAnalytics()
	local style = useStyle()
	local dispatch = useDispatch()

	local color = style.Theme.TextDefault.Color
	local textSize = style.Font.BaseSize * style.Font.CaptionBody.RelativeSize

	local active, setActive = React.useState(false)

	local localization = useLocalization({
		oneCaptureLabel = "Feature.Captures.Label.OneCapture",
		multipleCapturesLabel = {
			"Feature.Captures.Label.CaptureCounts",
			numberOfCaptures = props.itemCount,
		},
		tooltipTitle = "Feature.Captures.Title.CaptureStorageTooltipTitle",
		tooltipBody = "Feature.Captures.Label.CaptureStorageTooltipLabel",
	})

	local result = useSelector(function(byRoduxKey)
		return byRoduxKey[Constants.RoduxKey].Captures
	end)

	local result2 = useSelector(function(byRoduxKey)
		return byRoduxKey[Constants.RoduxKey].Carousel.IsOpen
	end)

	React.useEffect(function()
		if result2 then
			setActive(false)
		end
	end, { result2 })

	local onActivated = React.useCallback(function()
		setActive(false)
		analytics.fireEvent(EventNames.CapturesManagerOpened)
		dispatch(CaptureManagerOpened())
	end, {})

	local callback = React.useCallback(function(_)
		setActive(not active)
	end, { active })

	local captureStorageUsage = React.useMemo(function()
		return getCaptureStorageUsage(result)
	end, { result })

	local label = if props.itemCount == 1 then localization.oneCaptureLabel else localization.multipleCapturesLabel

	if not props.enableCapturesBulkManagement then
		return nil
	end

	local text = `{label}{captureStorageUsage ~= "" and ", " or ""}{captureStorageUsage}`

	local ref = React.useRef(nil)
	usePingLazyRenderResizing(ref, text)

	return React.createElement("Frame", {
		BackgroundColor3 = style.Theme.BackgroundDefault.Color,
		BackgroundTransparency = style.Theme.BackgroundDefault.Transparency,
		BorderSizePixel = 0,
		LayoutOrder = props.LayoutOrder,
		Size = UDim2.new(1, 0, 0, 36),
	}, {
		GridLayout = React.createElement("UIGridLayout", {
			CellSize = UDim2.new(0.5, -4, 0, 36),
			FillDirection = Enum.FillDirection.Horizontal,
			FillDirectionMaxCells = 2,
			HorizontalAlignment = Enum.HorizontalAlignment.Right,
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Center,
		}),

		IconFrame = React.createElement("Frame", {
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 0),
		}, {
			ListLayout = React.createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Horizontal,
				HorizontalAlignment = Enum.HorizontalAlignment.Right,
				SortOrder = Enum.SortOrder.LayoutOrder,
				VerticalAlignment = Enum.VerticalAlignment.Center,
			}),

			SettingIcon = React.createElement(IconButton, {
				icon = Images["icons/common/settings"],
				iconSize = IconSize.Medium,
				onActivated = onActivated,
				showBackground = false,
				size = UDim2.fromOffset(36, 36),
			}),
		}),

		TextFrame = React.createElement(
			"Frame",
			{ BackgroundTransparency = 1 },
			{
				ListLayout = React.createElement("UIListLayout", {
					FillDirection = Enum.FillDirection.Horizontal,
					HorizontalAlignment = Enum.HorizontalAlignment.Left,
					Padding = UDim.new(0, 4),
					SortOrder = Enum.SortOrder.LayoutOrder,
					VerticalAlignment = Enum.VerticalAlignment.Center,
				}),
				ItemCountAndStorageSpaceLabel = React.createElement("TextLabel", {
					AutomaticSize = Enum.AutomaticSize.X,
					BackgroundTransparency = 1,
					FontFace = normalizeFontFace(style.Tokens.Typography.BodySmall.Font),
					LayoutOrder = 1,
					Size = UDim2.fromOffset(0, 20),
					Text = text,
					TextColor3 = color,
					TextSize = textSize,
					TextWrapped = false,
					TextXAlignment = Enum.TextXAlignment.Left,
					ref = ref,
				}),

				InfoIconWithTooltip = withTooltip({
					headerText = localization.tooltipTitle,
					bodyText = localization.tooltipBody,
				}, {
					preferredOrientation = TooltipOrientation.Bottom,
					guiTarget = CoreGui,
					DisplayOrder = 100,
					active = active,
				}, function(callback2)
					local function fn2(p)
						setActive(false)
						callback2(p)
					end
					return React.createElement(Interactable, {
						AnchorPoint = Vector2.new(1, 0.5),
						BackgroundTransparency = 1,
						LayoutOrder = 2,
						Position = UDim2.fromScale(1, 0.5),
						Size = UDim2.fromOffset(16, 16),
						[React.Change.AbsolutePosition] = fn2,
						[React.Change.AbsoluteSize] = fn2,
						[React.Event.Activated] = callback,
					}, {
						InfoIcon = React.createElement(ImageSetLabel, {
							Size = UDim2.fromScale(1, 1),
							BackgroundTransparency = 1,
							Image = Images["icons/actions/info_small"],
						}),
					})
				end),
			}
		),
	})
end

fn = CapturesPolicy.connect(function(p)
	return {
		enableCapturesBulkManagement = p.enableCapturesBulkManagement(),
	}
end)(fn)

return fn