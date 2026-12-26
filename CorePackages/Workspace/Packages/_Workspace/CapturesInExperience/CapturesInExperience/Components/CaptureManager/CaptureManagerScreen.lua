local Package = script.Parent.Parent.Parent
local parent = Package.Parent

local Dash = require(parent.Dash)
local Foundation = require(parent.Foundation)
local Localization = require(parent.Localization)
local React = require(parent.React)
local RoactUtils = require(parent.RoactUtils)
local RobloxAppHooks = require(parent.RobloxAppHooks)
local UIBlox = require(parent.UIBlox)

local Images = UIBlox.App.ImageSet.Images
local ImageSetButton = UIBlox.Core.ImageSet.ImageSetButton
local GridView = UIBlox.App.Grid.GridView
local useStyle = UIBlox.Core.Style.useStyle

local ScrollBarVisibility = Foundation.Enums.ScrollBarVisibility
local ScrollView = Foundation.ScrollView
local Text = Foundation.Text
local View = Foundation.View

local useAnalytics = require(Package.Analytics.useAnalytics)
local useCallback = React.useCallback
local useDispatch = RoactUtils.Hooks.RoactRodux.useDispatch
local useLocalization = Localization.Hooks.useLocalization
local useScreenSize = RobloxAppHooks.useScreenSize
local useSelector = RoactUtils.Hooks.RoactRodux.useSelector
local useState = React.useState
local useTopbarInsetHeight = require(Package.Hooks.useTopbarInsetHeight)

local CaptureManagerClosed = require(Package.Actions.CaptureManagerClosed)
local CaptureManagerItem = require(Package.Components.CaptureManager.CaptureManagerItem)
local CaptureManagerCTAContainer = require(Package.Components.CaptureManager.CaptureManagerCTAContainer)
local Constants = require(Package.Constants)
local DeleteCaptures = require(Package.Thunks.DeleteCaptures)
local DeleteWarningModal = require(Package.Components.Common.DeleteWarningModal)
local EventNames = require(Package.Analytics.EventNames)
local PermissionModal = require(Package.Components.Common.PermissionModal)
local ShowMoreButton = require(Package.Components.Common.ShowMoreButton)
local ToastContainer = require(Package.Components.Common.ToastContainer)
local Types = require(Package.Types)
local UpdateSelectedCaptures = require(Package.Actions.UpdateSelectedCaptures)

local udim = UDim2.fromOffset(32, 32)

local function getItemsPerRow(width: number): number -- 2 equivalent calls inferred from this helper
	return math.clamp(math.floor(width / 90), 1, 3)
end

local function getGalleryItemSize(clamped: number, width: number): Vector2 -- 1 equivalent call inferred from this helper
	local itemsPerRow = getItemsPerRow(width) -- inferred equivalent call
	width -= (itemsPerRow - 1) * 4

	local ratio = width / itemsPerRow
	local product = ratio * clamped

	return Vector2.new(math.floor(ratio), math.floor(product))
end

local function renderItem(capture, captureIndex: number)
	return React.createElement(CaptureManagerItem, {
		capture = capture,
		captureIndex = captureIndex,
	})
end

local function CaptureManagerScreen(_)
	local analytics = useAnalytics()
	local dispatch = useDispatch()
	local style = useStyle()

	local topbarInsetHeight = useTopbarInsetHeight()

	local result = useSelector(function(byRoduxKey)
		return byRoduxKey[Constants.RoduxKey].Captures
	end)

	local result2 = useSelector(function(byRoduxKey)
		return byRoduxKey[Constants.RoduxKey].CaptureManager.SelectedCaptures
	end)

	local result3 = useSelector(function(byRoduxKey)
		return byRoduxKey[Constants.RoduxKey].CaptureManager.IsOpen
	end)

	local localization = useLocalization({
		cancelSelectAllAction = "Feature.Captures.Action.CancelSelectAllCaptures",
		selectAllAction = "Feature.Captures.Action.SelectAllCaptures",
	})

	local ref = React.useRef(nil)
	local state, setState = useState(Vector2.new(0, 0))
	local isDisabled, setIsDisabled = useState(false)
	local visible, setVisible = useState(false)
	local state2, setState2 = React.useState(24)
	local selectAllAction
	if #result2 == 0 then
		selectAllAction = localization.selectAllAction
	else
		selectAllAction = localization.cancelSelectAllAction
	end
	local screenSize = useScreenSize()

	React.useEffect(function()
		if ref.current then
			setState(ref.current.AbsoluteSize)
		end
	end, {})

	local onAbsoluteSizeChanged = useCallback(function(guiObject)
		setState(guiObject.AbsoluteSize)
	end, {})

	local callback = useCallback(function()
		setIsDisabled(false)
		dispatch(CaptureManagerClosed())
	end, {})

	local openPermissionModal = useCallback(function()
		setVisible(true)
	end, {})

	local closeModal = useCallback(function()
		setVisible(false)
	end, {})

	local deleteItem = useCallback(function()
		dispatch(DeleteCaptures(result2))
	end, { result2 })

	local onActivated = useCallback(function()
		if #result2 == 0 then
			dispatch(UpdateSelectedCaptures(result))
			analytics.fireEvent(EventNames.CapturesManagerSelectAllActivated)
		else
			dispatch(UpdateSelectedCaptures({}))
		end
	end, { result2, result })

	local onActivated2 = React.useCallback(function()
		setState2(state2 + 24)
	end, { state2 })

	local items = React.useMemo(function()
		local min = math.min(#result, state2)
		return Dash.slice(result, 1, min)
	end, { result, state2 })

	if not result3 then
		return nil
	end

	local flag = state.X > 0 and state.Y > 0
	local clamped = math.clamp(screenSize.Y / screenSize.X, 3 / 7, 1)
	local y = state.Y
	local width = state.X - 41
	local galleryItemSize = getGalleryItemSize(clamped, width) -- inferred equivalent call
	local isHorizontal = width > y
	local height = if isHorizontal then 44 else 82
	local maxHeight = (galleryItemSize.Y + 4) * math.ceil(#result / getItemsPerRow(width)) -- inferred equivalent call

	return React.createElement(View, {
		BorderSizePixel = 0,
		onAbsoluteSizeChanged = onAbsoluteSizeChanged,
		Position = UDim2.fromOffset(0, -topbarInsetHeight),
		ref = ref,
		Size = UDim2.new(1, 0, 1, topbarInsetHeight),
		tag = "bg-surface-100",
	}, {
		CaptureManagerContainer = React.createElement(
			View,
			{
				tag = "bg-action-subtle size-full padding-bottom-small padding-right-small padding-left-xxlarge padding-top-xxlarge gap-xsmall col align-x-center align-y-top",
			},
			{
				TitleFrame = React.createElement(View, {
					LayoutOrder = 1,
					Size = UDim2.new(1, 0, 0, 32),
					tag = "bg-action-subtle",
					ZIndex = 2,
				}, {
					CloseButton = React.createElement(ImageSetButton, {
						AnchorPoint = Vector2.new(0, 0.5),
						BackgroundTransparency = 1,
						Image = Images["icons/navigation/close"],
						ImageColor3 = style.Theme.IconEmphasis.Color,
						ImageTransparency = style.Theme.IconEmphasis.Transparency,
						Position = UDim2.new(0, 0, 0.5, 0),
						Size = udim,
						[React.Event.Activated] = callback,
					}),

					SelectOrDeselectAllButton = React.createElement(Text, {
						LayoutOrder = 1,
						onActivated = onActivated,
						Position = UDim2.new(1, -16, 0.5, 2),
						tag = "auto-x anchor-center-right bg-action-subtle size-0-full text-defaults text-align-x-center text-align-y-center text-title-large",
						Text = selectAllAction,
						ZIndex = 2,
					}),
				}),

				ScrollingFrame = React.createElement(ScrollView, {
					BorderSizePixel = 0,
					LayoutOrder = 2,
					scroll = {
						AutomaticCanvasSize = Enum.AutomaticSize.Y,
						CanvasSize = UDim2.fromScale(1, 0),
						ScrollingDirection = Enum.ScrollingDirection.Y,
						scrollBarVisibility = ScrollBarVisibility.None,
					},
					Size = UDim2.new(1, 0, 1, -(height + 40)),
					tag = "bg-action-subtle gap-xsmall col align-x-center align-y-top",
				}, {
					GridView = flag and React.createElement(GridView, {
						itemPadding = Vector2.new(4, 4),
						items = items,
						itemSize = galleryItemSize,
						LayoutOrder = 1,
						maxHeight = maxHeight,
						renderItem = renderItem,
						Size = UDim2.fromScale(1, 0.9),
					}),

					ShowMoreButton = state2 < #result and React.createElement(ShowMoreButton, {
						buttonHeight = 40,
						LayoutOrder = 2,
						onActivated = onActivated2,
					}),
				}),

				CTAContainer = React.createElement(CaptureManagerCTAContainer, {
					deleteItem = deleteItem,
					height = height,
					isDisabled = isDisabled,
					isHorizontal = isHorizontal,
					LayoutOrder = 3,
					openPermissionModal = openPermissionModal,
					width = width,
					ZIndex = 2,
				}),
			}
		),

		DeleteWarningModal = React.createElement(DeleteWarningModal, {
			deleteItem = deleteItem,
			zIndex = 3,
		}),

		PermissionModal = React.createElement(PermissionModal, {
			closeModal = closeModal,
			visible = visible,
			zIndex = 3,
		}),

		ToastsFrame = React.createElement(View, {
			tag = "bg-action-subtle size-full",
			ZIndex = Constants.ZIndex.Toasts,
		}, {
			ToastContainer = React.createElement(ToastContainer),
		}),
	})
end

return CaptureManagerScreen