local Package = script.Parent.Parent.Parent
local parent = Package.Parent

local Localization = require(parent.Localization)
local React = require(parent.React)
local RoactUtils = require(parent.RoactUtils)
local SocialStopwatch = require(parent.SocialStopwatch)
local UIBlox = require(parent.UIBlox)
local Foundation = require(parent.Foundation)
local normalizeFontFace = Foundation.Utility.normalizeFontFace

local IconButton = UIBlox.App.Button.IconButton
local IconSize = UIBlox.App.Constant.IconSize
local Images = UIBlox.App.ImageSet.Images
local useStyle = UIBlox.Core.Style.useStyle

local useAnalytics = require(Package.Analytics.useAnalytics)
local useDispatch = RoactUtils.Hooks.RoactRodux.useDispatch
local useLocalization = Localization.Hooks.useLocalization
local useRef = React.useRef
local useSelector = RoactUtils.Hooks.RoactRodux.useSelector

local CapturesPolicy = require(Package.App.CapturesPolicy)
local CaptureType = require(Package.Enums.CaptureType)
local Constants = require(Package.Constants)
local DeleteWarningModalOpened = require(Package.Actions.DeleteWarningModalOpened)
local EventNames = require(Package.Analytics.EventNames)
local ExternalShareSourceType = require(Package.Enums.ExternalShareSourceType)
local getIsDeleteWarningModalOptedOut = require(Package.Utils.getIsDeleteWarningModalOptedOut)
local getSaveToStoragePermission = require(Package.Utils.getSaveToStoragePermission)
local ShareCapture = require(Package.Thunks.ShareCapture)
local Types = require(Package.Types)

local defineFastInt = game:DefineFastInt("CapturesSaveToExternalStorageLimit", 10)

local FFlagEnableCapturesGalleryRetrievalCoreScript = require(Package.Flags.FFlagEnableCapturesGalleryRetrievalCoreScript)

local udim = UDim2.new(0.33, 0, 0, 36)

local function fn(props)
	local analytics = useAnalytics()
	local dispatch = useDispatch()
	local style = useStyle()

	local ref = useRef(0)

	local result = useSelector(function(byRoduxKey)
		return byRoduxKey[Constants.RoduxKey].CaptureManager.SelectedCaptures
	end)

	local state, setState = React.useState(false)

	local numberOfCaptures = #result
	local isDisabled = #result == 0 or #result > 1
	local isDisabled2 = #result == 0 or #result > defineFastInt
	local isDisabled3 = #result == 0
	local fillDirection = if props.isHorizontal then Enum.FillDirection.Horizontal else Enum.FillDirection.Vertical
	local textXAlignment = if props.isHorizontal then Enum.TextXAlignment.Left else Enum.TextXAlignment.Center
	local udim_2
	if props.isHorizontal then
		udim_2 = UDim2.new(0, props.width - 279, 0, props.height)
	else
		udim_2 = UDim2.new(1, 0, 0, 38)
	end
	local udim_3
	if props.isHorizontal then
		udim_3 = UDim2.new(0, 279, 0, props.height)
	else
		udim_3 = UDim2.new(1, 0, 0, 44)
	end

	local localization = useLocalization({
		selectCaptureLabel = "Feature.Captures.Label.SelectCapture",
		oneCaptureSelectedLabel = "Feature.Captures.Label.OneCaptureSelected",
		multipleCapturesSelectedLabel = {
			"Feature.Captures.Label.MultipleCapturesSelected",
			numberOfCaptures = numberOfCaptures,
		},
	})

	React.useEffect(function()
		local found = false
		if FFlagEnableCapturesGalleryRetrievalCoreScript then
			for _, v in result do
				if v.CaptureType == Enum.CaptureType.Video then
					found = true
					break
				end
			end
		else
			for _, v in result do
				if v.type == CaptureType.Video then
					found = true
					break
				end
			end
		end
		setState(found)
	end, { result })

	local callback = React.useCallback(function()
		if numberOfCaptures == 0 then
			return localization.selectCaptureLabel
		elseif numberOfCaptures == 1 then
			return localization.oneCaptureSelectedLabel
		end
		return localization.multipleCapturesSelectedLabel
	end, { numberOfCaptures })

	local callback2 = React.useCallback(function(): boolean
		if props.isDisabled then
			return true
		end

		local unixTimestampMillis = DateTime.now().UnixTimestampMillis

		return unixTimestampMillis - ref.current < 500
	end, { props.isDisabled })

	local callback3 = React.useCallback(function()
		ref.current = DateTime.now().UnixTimestampMillis
	end, {})

	local onActivated = React.useCallback(function()
		if callback2() or #result == 0 then
			return
		end

		getSaveToStoragePermission(result, props.openPermissionModal, dispatch)
		analytics.fireEvent(EventNames.CapturesManagerBulkSaveToExternalStorageActivated)
		callback3()
	end, { result, callback2, callback3, props.openPermissionModal })

	local onActivated2 = React.useCallback(
		function()
			if callback2() or isDisabled then
				return
			end

			local entry = result[1]
			callback3()

			if state then
				analytics.fireEvent(EventNames.CapturesManagerShareVideoActivated)
			end
			analytics.fireEvent(EventNames.CapturesManagerShareActivated)
			if not SocialStopwatch.Stopwatch.get(SocialStopwatch.Events.CaptureShared) then
				SocialStopwatch.Stopwatch.start(SocialStopwatch.Events.CaptureShared)
			end
			dispatch(ShareCapture(entry, ExternalShareSourceType.CapturesManager))
		end,
		{
			callback2,
			isDisabled,
			state,
			props.isDisabled,
			callback3,
			result,
		}
	)

	local onActivated3 = React.useCallback(
		function()
			if callback2() or isDisabled3 then
				return
			end

			callback3()

			analytics.fireEvent(EventNames.CapturesDeleteActivatedInCaptureManager)
			local isDeleteWarningModalOptedOut = getIsDeleteWarningModalOptedOut()
			if isDeleteWarningModalOptedOut then
				assert(props.deleteItem ~= nil, "props.deleteItem should not be nil")
				props.deleteItem()
			else
				dispatch(DeleteWarningModalOpened())
			end
		end,
		{ callback2, isDisabled3, props.deleteItem, props.isDisabled, callback3 }
	)

	return React.createElement("Frame", {
		BackgroundColor3 = style.Theme.BackgroundContrast.Color,
		BackgroundTransparency = style.Theme.BackgroundContrast.Transparency,
		BorderSizePixel = 0,
		LayoutOrder = props.LayoutOrder,
		Size = UDim2.new(1, 0, 0, props.height),
		ZIndex = props.ZIndex,
	}, {
		Layout = React.createElement("UIListLayout", {
			FillDirection = fillDirection,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			Padding = UDim.new(0, 0),
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Center,
		}),

		Padding = React.createElement("UIPadding", { PaddingRight = UDim.new(0, 16) }),

		CapturesLabel = React.createElement("TextLabel", {
			AnchorPoint = Vector2.new(1, 0.5),
			AutomaticSize = Enum.AutomaticSize.X,
			BackgroundTransparency = 1,
			FontFace = normalizeFontFace(style.Tokens.Typography.TitleLarge.Font),
			LayoutOrder = 1,
			Position = UDim2.new(1, 0, 1, 0),
			Size = udim_2,
			Text = callback(),
			TextColor3 = style.Theme.TextEmphasis.Color,
			TextSize = style.Font.BaseSize * style.Font.CaptionHeader.RelativeSize,
			TextXAlignment = textXAlignment,
			TextYAlignment = Enum.TextYAlignment.Center,
			ZIndex = 1,
		}),

		CTAContainer = React.createElement("Frame", {
			BackgroundColor3 = style.Theme.BackgroundContrast.Color,
			BackgroundTransparency = style.Theme.BackgroundContrast.Transparency,
			BorderSizePixel = 0,
			LayoutOrder = props.LayoutOrder,
			Size = udim_3,
			ZIndex = props.ZIndex,
		}, {
			Layout = React.createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Horizontal,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				SortOrder = Enum.SortOrder.LayoutOrder,
				VerticalAlignment = Enum.VerticalAlignment.Center,
			}),

			BulkSaveButton = React.createElement(IconButton, {
				backgroundColor = style.Theme.BackgroundUIContrast,
				icon = Images["icons/actions/download_medium"],
				iconSize = IconSize.Medium,
				isDisabled = isDisabled2,
				layoutOrder = 1,
				onActivated = onActivated,
				size = udim,
			}),

			BulkShareButton = props.enableShareCaptureCTA and React.createElement(IconButton, {
				backgroundColor = style.Theme.BackgroundUIContrast,
				icon = Images["icons/actions/share"],
				iconSize = IconSize.Medium,
				isDisabled = isDisabled,
				layoutOrder = 1,
				onActivated = onActivated2,
				size = udim,
			}),

			BulkDeleteButton = React.createElement(IconButton, {
				icon = Images["icons/actions/edit/delete"],
				iconSize = IconSize.Medium,
				isDisabled = isDisabled3,
				layoutOrder = 2,
				onActivated = onActivated3,
				size = udim,
			}),
		}),
	})
end

fn = CapturesPolicy.connect(function(p)
	return { enableShareCaptureCTA = p.enableShareCaptureCTA() }
end)(fn)

return fn