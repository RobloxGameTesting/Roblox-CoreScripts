local Package = script.Parent.Parent.Parent
local parent = Package.Parent

local MomentsCommon = require(parent.MomentsCommon)
local React = require(parent.React)
local RoactUtils = require(parent.RoactUtils)
local Signals = require(parent.Signals)
local SocialStopwatch = require(parent.SocialStopwatch)
local UIBlox = require(parent.UIBlox)

local GetMomentsCapabilities = MomentsCommon.Stores.GetMomentsCapabilities
local IconButton = UIBlox.App.Button.IconButton
local Images = UIBlox.App.ImageSet.Images
local useStyle = UIBlox.Core.Style.useStyle

local useAnalytics = require(Package.Analytics.useAnalytics)
local useDispatch = RoactUtils.Hooks.RoactRodux.useDispatch
local useRef = React.useRef
local useSelector = RoactUtils.Hooks.RoactRodux.useSelector

local canCreateMoments = require(Package.Utils.canCreateMoments)
local CapturesPolicy = require(Package.App.CapturesPolicy)
local CaptureType = require(Package.Enums.CaptureType)
local CheckMomentsEligibility = require(Package.Thunks.CheckMomentsEligibility)
local Constants = require(Package.Constants)
local DeleteWarningModalOpened = require(Package.Actions.DeleteWarningModalOpened)
local EventNames = require(Package.Analytics.EventNames)
local ExternalShareSourceType = require(Package.Enums.ExternalShareSourceType)
local getIsDeleteWarningModalOptedOut = require(Package.Utils.getIsDeleteWarningModalOptedOut)
local getCaptureObject = require(Package.Utils.getCaptureObject)
local getSaveToStoragePermission = require(Package.Utils.getSaveToStoragePermission)
local isEligibleForMoments = require(Package.Utils.isEligibleForMoments)
local ShareCapture = require(Package.Thunks.ShareCapture)
local StartMomentsCreationFlow = require(Package.Thunks.StartMomentsCreationFlow)
local Types = require(Package.Types)

local FFlagEnableCapturesGalleryRetrievalCoreScript = require(Package.Flags.FFlagEnableCapturesGalleryRetrievalCoreScript)
local FFlagCapturesCarouselMomentsButton = require(Package.Flags.FFlagCapturesCarouselMomentsButton)
local FFlagCreateMomentsToast = require(Package.Flags.FFlagCreateMomentsToast)

local FIntMomentsInExperienceMinCaptureSeconds = require(Package.Flags.FIntMomentsInExperienceMinCaptureSeconds)

local udim = UDim.new(0.12, 0)
local udim_2 = UDim2.fromOffset(36, 36)
local udim_3 = UDim.new(0, 8)

local CapturesCarousel = MomentsCommon.Analytics.FunnelEventNames.CreationIntentSource.CapturesCarousel

local list = { 0, -1, 1 }

local function canCreateMomentFromCapture(sound): boolean -- 2 equivalent calls inferred from this helper
	if sound == nil then
		return false
	end

	if sound.CaptureType ~= Enum.CaptureType.Video then
		return true
	end

	local timeLength = sound.TimeLength
	return type(timeLength) == "number" and timeLength >= FIntMomentsInExperienceMinCaptureSeconds
end

local function fn(props)
	local analytics = useAnalytics()
	local dispatch = useDispatch()
	local style = useStyle()

	local ref = useRef(0)

	local result = useSelector(function(byRoduxKey)
		local selectedCaptureIndex = byRoduxKey[Constants.RoduxKey].Carousel.SelectedCaptureIndex
		return byRoduxKey[Constants.RoduxKey].Captures[selectedCaptureIndex]
	end)

	local v = FFlagCapturesCarouselMomentsButton and FFlagCreateMomentsToast
	local v2 = if v
		then useSelector(function(byRoduxKey)
			return byRoduxKey[Constants.RoduxKey].Captures
		end)
		else nil

	local v3 = if v
		then useSelector(function(byRoduxKey)
			return byRoduxKey[Constants.RoduxKey].Carousel.SelectedCaptureIndex
		end)
		else nil

	local state = false
	if v then
		local setState
		state, setState = React.useState(function()
			return canCreateMoments()
		end)

		React.useEffect(function()
			return Signals.createEffect(function(p)
				GetMomentsCapabilities(p).getCanCreateMoments(p)
				setState(canCreateMoments())
			end)
		end, {})
	end

	if v then
		React.useEffect(function()
			if v2 == nil or v3 == nil or not state then
				return
			end

			if v2[v3] == nil then
				return
			end

			local sourceUniverseIdSet = {}
			for _, item in list do
				local entry = v2[v3 + item]
				local captureObject = if entry then getCaptureObject(entry) else nil
				if
					captureObject
					and canCreateMomentFromCapture(captureObject) -- inferred equivalent call
					and not sourceUniverseIdSet[captureObject.SourceUniverseId]
				then
					sourceUniverseIdSet[captureObject.SourceUniverseId] = true
					dispatch(CheckMomentsEligibility(captureObject.SourceUniverseId))
				end
			end
		end, { v2, v3, state, dispatch })
	end

	local v4 = if v
		then React.useMemo(function()
			if result == nil then
				return nil
			end

			return getCaptureObject(result)
		end, { result })
		else nil

	local sourceUniverseId = if v4 then v4.SourceUniverseId else nil

	local v5 = if v
		then useSelector(function(byRoduxKey)
			if sourceUniverseId == nil then
				return false
			end

			return isEligibleForMoments(byRoduxKey[Constants.RoduxKey].MomentsEligibility, sourceUniverseId)
		end)
		else false
	local sound = if v5 then v4 else nil

	local callback = React.useCallback(function(): boolean
		if props.isDisabled then
			return true
		end

		local unixTimestampMillis = DateTime.now().UnixTimestampMillis

		return unixTimestampMillis - ref.current < 500
	end, { props.isDisabled })

	local callback2 = React.useCallback(function()
		local unixTimestampMillis = DateTime.now().UnixTimestampMillis
		ref.current = unixTimestampMillis
	end, {})

	local onActivated = React.useCallback(function()
		if callback() then
			return
		end

		getSaveToStoragePermission(
			if FFlagEnableCapturesGalleryRetrievalCoreScript then { result } else result,
			props.openPermissionModal,
			dispatch
		)
		callback2()

		if if FFlagEnableCapturesGalleryRetrievalCoreScript then result.CaptureType == Enum.CaptureType.Video else result.type == CaptureType.Video then
			analytics.fireEvent(EventNames.CapturesCarouselVideoSaveToExternalStorageActivated)
		else
			analytics.fireEvent(EventNames.CapturesCarouselSaveToExternalStorageActivated)
		end
	end, { result, callback, callback2, props.openPermissionModal })

	local onActivated2 = React.useCallback(function()
		if callback() then
			return
		end

		callback2()

		if if FFlagEnableCapturesGalleryRetrievalCoreScript then result.CaptureType == Enum.CaptureType.Video else result.type == CaptureType.Video then
			analytics.fireEvent(EventNames.CapturesCarouselVideoShareActivated)
		else
			analytics.fireEvent(EventNames.CapturesCarouselShareActivated)
		end

		if SocialStopwatch.Stopwatch.get(SocialStopwatch.Events.CaptureShared) == nil then
			SocialStopwatch.Stopwatch.start(SocialStopwatch.Events.CaptureShared)
		end

		dispatch(ShareCapture(result, ExternalShareSourceType.CapturesCarousel))
	end, { result, props.isDisabled, callback, callback2 })

	local onActivated3 = if v
		then React.useCallback(
			function()
				if sound == nil or callback() then
					return
				end

				callback2()

				local creationSessionId = game:GetService("HttpService"):GenerateGUID(false)
				dispatch(StartMomentsCreationFlow(sound, creationSessionId, CapturesCarousel))
				analytics.fireEvent(EventNames.XExpMomentCreationStarted, {
					creationSessionId = creationSessionId,
					source = CapturesCarousel,
				})
				analytics.fireEvent(EventNames.CapturesCarouselCreateMomentActivated)
			end,
			{ sound, callback, callback2, analytics.fireEvent, dispatch }
		)
		else nil

	local onActivated4 = React.useCallback(function()
		if callback() then
			return
		end

		callback2()

		if if FFlagEnableCapturesGalleryRetrievalCoreScript then result.CaptureType == Enum.CaptureType.Video else result.type == CaptureType.Video then
			analytics.fireEvent(EventNames.CapturesVideoDeleteActivatedInCarousel)
		else
			analytics.fireEvent(EventNames.CapturesDeleteActivatedInCarousel)
		end

		local isDeleteWarningModalOptedOut = getIsDeleteWarningModalOptedOut()
		if isDeleteWarningModalOptedOut then
			assert(props.deleteItem ~= nil, "props.deleteItem should not be nil")
			props.deleteItem()
		else
			dispatch(DeleteWarningModalOpened())
		end
	end, { result, props.deleteItem, props.isDisabled, callback, callback2 })

	return React.createElement("Frame", {
		AutomaticSize = Enum.AutomaticSize.None,
		BackgroundColor3 = style.Theme.BackgroundContrast.Color,
		BackgroundTransparency = style.Theme.BackgroundContrast.Transparency,
		BorderSizePixel = 0,
		LayoutOrder = props.LayoutOrder,
		Size = UDim2.new(1, 0, 0, props.height),
		ZIndex = props.ZIndex,
	}, {
		UICorner = React.createElement("UICorner", { CornerRadius = udim_3 }),

		UIPadding = React.createElement("UIPadding", {
			PaddingLeft = UDim.new(0, 12),
			PaddingRight = UDim.new(0, 12),
		}),

		Layout = React.createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			Padding = udim,
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Center,
		}),

		CreateMomentButton = if FFlagCapturesCarouselMomentsButton and onActivated3 and sound and canCreateMomentFromCapture(sound) -- inferred equivalent call
			then React.createElement(IconButton, {
				backgroundColor = style.Theme.BackgroundUIContrast,
				icon = Images["icons/brands/moments"],
				layoutOrder = 0,
				onActivated = onActivated3,
				showBackground = false,
				size = udim_2,
			})
			else nil,

		SaveButton = if FFlagEnableCapturesGalleryRetrievalCoreScript
			then React.createElement(IconButton, {
				backgroundColor = style.Theme.BackgroundUIContrast,
				icon = Images["icons/actions/download_medium"],
				layoutOrder = 1,
				onActivated = onActivated,
				showBackground = false,
				size = udim_2,
			})
			else React.createElement(IconButton, {
				backgroundColor = style.Theme.BackgroundUIContrast,
				icon = Images["icons/actions/download_medium"],
				layoutOrder = 1,
				onActivated = onActivated,
				showBackground = false,
				size = udim_2,
			}),

		ShareButton = props.enableShareCaptureCTA and React.createElement(IconButton, {
			backgroundColor = style.Theme.BackgroundUIContrast,
			icon = Images["icons/actions/share"],
			layoutOrder = 2,
			onActivated = onActivated2,
			showBackground = false,
			size = udim_2,
		}),

		DeleteButton = React.createElement(IconButton, {
			icon = Images["icons/actions/edit/delete"],
			layoutOrder = 4,
			onActivated = onActivated4,
			showBackground = false,
			size = udim_2,
		}),
	})
end

fn = CapturesPolicy.connect(function(p)
	return { enableShareCaptureCTA = p.enableShareCaptureCTA() }
end)(fn)

return fn