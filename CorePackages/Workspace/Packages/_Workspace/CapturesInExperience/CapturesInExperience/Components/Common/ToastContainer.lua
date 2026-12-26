local Package = script.Parent.Parent.Parent
local parent = Package.Parent

local HttpService = game:GetService("HttpService")
local UserInputService = game:GetService("UserInputService")

local Dash = require(parent.Dash)
local Foundation = require(parent.Foundation)
local Localization = require(parent.Localization)
local React = require(parent.React)
local RoactUtils = require(parent.RoactUtils)
local SocialStopwatch = require(parent.SocialStopwatch)
local UIBlox = require(parent.UIBlox)

local IconName = Foundation.Enums.IconName
local Images = UIBlox.App.ImageSet.Images
local Toast = UIBlox.App.Dialog.Toast

local useAnalytics = require(Package.Analytics.useAnalytics)
local useDispatch = RoactUtils.Hooks.RoactRodux.useDispatch
local useLocalization = Localization.Hooks.useLocalization
local useSelector = RoactUtils.Hooks.RoactRodux.useSelector

local CapturesToastType = require(Package.Enums.CapturesToastType)
local CaptureType = require(Package.Enums.CaptureType)
local CarouselOpened = require(Package.Actions.CarouselOpened)
local Constants = require(Package.Constants)
local EventNames = require(Package.Analytics.EventNames)
local ExternalShareSourceType = require(Package.Enums.ExternalShareSourceType)
local getSaveToStoragePermission = require(Package.Utils.getSaveToStoragePermission)
local ShareCapture = require(Package.Thunks.ShareCapture)
local StartMomentsCreationFlow = require(Package.Thunks.StartMomentsCreationFlow)
local ToastVanished = require(Package.Actions.ToastVanished)
local Types = require(Package.Types)

local ToastController = require(script.Parent.ToastController)

local SharedFlags = require(parent.SharedFlags)
local FFlagBuildExperienceInGameCaptureToChat = SharedFlags.FFlagBuildExperienceInGameCaptureToChat
local getMomentsCapabilities = require(parent.MomentsCommon).Stores.GetMomentsCapabilities
local FFlagCreateMomentsToast = require(Package.Flags.FFlagCreateMomentsToast)

local FFlagCapturesInExpMomentsToastDownloadButton = require(Package.Flags.FFlagCapturesInExpMomentsToastDownloadButton)

local FFlagCapturesInExpMomentsToastShareButton = require(Package.Flags.FFlagCapturesInExpMomentsToastShareButton)

local FFlagEnableCapturesGalleryRetrievalCoreScript = require(Package.Flags.FFlagEnableCapturesGalleryRetrievalCoreScript)
local FFlagCapturesOmitToastContentDuration = require(Package.Flags.FFlagCapturesOmitToastContentDuration)
local FFlagCapturesCarouselMomentsButton = require(Package.Flags.FFlagCapturesCarouselMomentsButton)

local captures = require(parent.MomentsCommon).Analytics.FunnelEventNames.CreationIntentSource.Captures

local _ = {
	captureSaved = "captureSaved",
	captureSavedToDevice = "captureSavedToDevice",
	capturesEnabled = "capturesEnabled",
	createAction = "createAction",
	discoverPostWatch = "discoverPostWatch",
	momentFailedDescription = "momentFailedDescription",
	momentFailedTitle = "momentFailedTitle",
	momentProcessingDescription = "momentProcessingDescription",
	momentProcessingTitle = "momentProcessingTitle",
	momentsTitle = "momentsTitle",
	openInFiles = "openInFiles",
	shareAction = "shareAction",
	shareCaptureDescription = "shareCaptureDescription",
	videoCaptureFailed = "videoCaptureFailed",
	videoCaptureInitializationCapturingAlreadyError = "videoCaptureInitializationCapturingAlreadyError",
	videoCaptureInitializationNoDeviceSupportError = "videoCaptureInitializationNoDeviceSupportError",
	videoCaptureInitializationNoSpaceOnDeviceError = "videoCaptureInitializationNoSpaceOnDeviceError",
	videoCaptureInitializationOtherError = "videoCaptureInitializationOtherError",
	videoCaptureOtherError = "videoCaptureOtherError",
	viewAction = "viewAction",
}

local isWindows = UserInputService:GetPlatform() == Enum.Platform.Windows
	or UserInputService:GetPlatform() == Enum.Platform.OSX

local function isVideoCapture(p): boolean -- 2 equivalent calls inferred from this helper
	if not p then
		return false
	end

	local captureInfo = p.captureInfo
	if not captureInfo then
		return false
	end

	if FFlagCapturesInExpMomentsToastDownloadButton and typeof(captureInfo) ~= "table" then
		return captureInfo.CaptureType == Enum.CaptureType.Video
	end

	if FFlagEnableCapturesGalleryRetrievalCoreScript then
		return captureInfo.CaptureType == Enum.CaptureType.Video
	end

	return captureInfo.type == CaptureType.Video
end

local dict = {
	[CapturesToastType.CaptureSavedToDevice] = {
		iconImage = Images["icons/status/success"],
		onActivated = if isWindows
			then function(p, _, p2)
				p.fireEvent(EventNames.CapturesSavedToDeviceToastOpenButtonActivated)
				if isVideoCapture(p2) then -- inferred equivalent call
					game:OpenVideosFolder()
				else
					game:OpenScreenshotsFolder()
				end
			end
			else nil,

		toastCTAKey = isWindows and "openInFiles" or nil,
		toastTitleKey = "captureSavedToDevice",
	},
	[CapturesToastType.CaptureTaken] = {
		iconImage = Images["icons/controls/screenshot"],
		onActivated = function(p, callback, p2)
			p.fireEvent(EventNames.CapturesShareToastButtonActivated)
			if isVideoCapture(p2) then -- inferred equivalent call
				p.fireEvent(EventNames.CapturesVideoShareToastButtonActivated)
			end

			if p2 and p2.captureInfo then
				if not SocialStopwatch.Stopwatch.get(SocialStopwatch.Events.CaptureShared) then
					SocialStopwatch.Stopwatch.start(SocialStopwatch.Events.CaptureShared)
				end
				callback(ShareCapture(p2.captureInfo, ExternalShareSourceType.Toast))
			end
		end,
		toastCTAKey = "shareAction",
		toastSubtitleKey = "shareCaptureDescription",
		toastTitleKey = "captureSaved",
	},
	[CapturesToastType.CaptureTakenWithAction] = {
		iconImage = Images["icons/controls/screenshot"],
		onActivated = function(_, _, p)
			if p and p.toastAction and p.captureInfo then
				p.toastAction.onActivated(p.captureInfo)
			end
		end,
		toastTitleKey = "captureSaved",
	},
	[CapturesToastType.CapturesActivated] = {
		iconImage = Images["icons/status/success"],
		toastTitleKey = "capturesEnabled",
	},
	[CapturesToastType.CaptureTakenWithMomentsCTA] = { duration = if FFlagCreateMomentsToast then 5 else nil },
	[CapturesToastType.MomentFailed] = {
		iconImage = Images["icons/status/alert"],
		toastSubtitleKey = "momentFailedDescription",
		toastTitleKey = "momentFailedTitle",
	},
	[CapturesToastType.MomentProcessing] = {},
	[CapturesToastType.VideoCaptureFailed] = {
		iconImage = Images["icons/status/alert"],
		toastTitleKey = "videoCaptureFailed",
	},
	[CapturesToastType.VideoCaptureInitializationCapturingAlreadyError] = {
		iconImage = Images["icons/status/alert"],
		toastTitleKey = "videoCaptureInitializationCapturingAlreadyError",
	},
	[CapturesToastType.VideoCaptureInitializationNoDeviceSupportError] = {
		iconImage = Images["icons/status/alert"],
		toastTitleKey = "videoCaptureInitializationNoDeviceSupportError",
	},
	[CapturesToastType.VideoCaptureInitializationNoSpaceOnDeviceError] = {
		iconImage = Images["icons/status/alert"],
		toastTitleKey = "videoCaptureInitializationNoSpaceOnDeviceError",
	},
	[CapturesToastType.VideoCaptureInitializationOtherError] = {
		iconImage = Images["icons/status/alert"],
		toastTitleKey = "videoCaptureInitializationOtherError",
	},
	[CapturesToastType.VideoCaptureOtherError] = {
		iconImage = Images["icons/status/alert"],
		toastTitleKey = "videoCaptureOtherError",
	},
	[CapturesToastType.ViewCapture] = {
		iconImage = Images["icons/controls/screenshot"],
		onActivated = function(p, callback)
			p.fireEvent(EventNames.CapturesViewToastButtonActivated)
			callback(CarouselOpened(1))
		end,
		toastCTAKey = "viewAction",
		toastTitleKey = "captureSaved",
	},
}

local function fn(p)
	local analytics = useAnalytics()
	local dispatch = useDispatch()

	local localization = useLocalization({
		captureSaved = "Feature.Captures.Toast.CaptureSaved",
		captureSavedToDevice = "Feature.Captures.Toast.CaptureSavedToDevice",
		capturesEnabled = "Feature.Captures.Toast.CapturesEnabled",
		createAction = "Feature.Captures.Action.Create",
		discoverPostWatch = "Feature.Captures.Description.DiscoverPostWatch",
		momentFailedDescription = "Feature.Moments.Label.MomentFailedToPostBody",
		momentFailedTitle = "Feature.Moments.Label.MomentFailedToPostTitle",
		momentProcessingDescription = "Feature.Captures.Description.MomentProcessing",
		momentProcessingTitle = "Feature.Captures.Toast.MomentProcessing",
		momentsTitle = "Feature.Captures.Toast.CreateMoment2",
		openInFiles = "Feature.Captures.Action.OpenInFiles",
		shareAction = "Feature.Captures.Action.Share",
		shareCaptureDescription = "Feature.Captures.Description.ShareCTA",
		videoCaptureFailed = "Feature.Captures.Toast.VideoCaptureFailed",
		videoCaptureInitializationCapturingAlreadyError = "Feature.Captures.Toast.VideoCaptureInitializationCapturingAlreadyError",
		videoCaptureInitializationNoDeviceSupportError = "Feature.Captures.Toast.VideoCaptureInitializationNoDeviceSupportError",
		videoCaptureInitializationNoSpaceOnDeviceError = "Feature.Captures.Toast.VideoCaptureInitializationNoSpaceOnDeviceError",
		videoCaptureInitializationOtherError = "Feature.Captures.Toast.VideoCaptureInitializationOtherError",
		videoCaptureOtherError = "Feature.Captures.Toast.VideoCaptureOtherError",
		viewAction = "Feature.Captures.Action.ViewCapture",
	})

	local result = useSelector(function(byRoduxKey)
		return byRoduxKey[Constants.RoduxKey].Toast.ToastType
	end)

	local result2 = useSelector(function(byRoduxKey)
		return byRoduxKey[Constants.RoduxKey].Toast.ToastConfig
	end)

	local result3 = useSelector(function(byRoduxKey)
		return byRoduxKey[Constants.RoduxKey].Toast.IsDismissed
	end)

	local callback = React.useCallback(function(key)
		if key then
			return localization[key]
		end
		return nil
	end)

	local result4 = React.useMemo(function()
		if result == CapturesToastType.None then
			return nil
		end

		local entry = dict[result]
		local v = result

		local function onDismissed() -- 1 equivalent call inferred from this helper
			if v == result then
				dispatch(ToastVanished())
			end
		end

		local onActivated
		if entry.onActivated then
			onActivated = function()
				entry.onActivated(analytics, dispatch, result2)
				onDismissed() -- inferred equivalent call
			end
		end

		local duration = entry.duration or Constants.ToastDuration

		local buttonText = callback(entry.toastCTAKey)
		if FFlagBuildExperienceInGameCaptureToChat and result2 and result2.toastAction then
			buttonText = result2.toastAction.text
		end

		return Dash.join(entry, {
			buttonText = buttonText,
			duration = duration,
			onActivated = onActivated,
			onDismissed = onDismissed,
			toastCTAKey = Dash.None,
			toastSubtitle = callback(entry.toastSubtitleKey),
			toastSubtitleKey = Dash.None,
			toastTitle = callback(entry.toastTitleKey),
			toastTitleKey = Dash.None,
		})
	end, { result, result2 })

	local v = if FFlagCapturesOmitToastContentDuration
		then React.useMemo(function()
			if result4 == nil then
				return nil
			end
			return Dash.join(result4, { duration = Dash.None })
		end, { result4 })
		else nil

	if not result4 then
		return nil
	end

	if
		result == CapturesToastType.CaptureTakenWithMomentsCTA
		and not getMomentsCapabilities(false).getCanCreateMoments(false)
	then
		return nil
	end

	if FFlagCreateMomentsToast then
		if result == CapturesToastType.CaptureTakenWithMomentsCTA then
			local v2
			if FFlagCapturesInExpMomentsToastShareButton and p.enableShareCaptureCTA then
				v2 = {
					icon = IconName.ArrowUpFromLandscapeRectangle,
					onActivated = function()
						if result2 and result2.captureInfo then
							if not SocialStopwatch.Stopwatch.get(SocialStopwatch.Events.CaptureShared) then
								SocialStopwatch.Stopwatch.start(SocialStopwatch.Events.CaptureShared)
							end
							dispatch(ShareCapture(result2.captureInfo, ExternalShareSourceType.Toast))
						end
						analytics.fireEvent(EventNames.CapturesCreateMomentToastShareActivated)
					end,
				}
			end

			return React.createElement(ToastController, {
				title = callback("momentsTitle"),
				text = callback("discoverPostWatch"),
				icon = "icons/brands/moments_large",
				actionText = callback("createAction"),
				onAction = function()
					if result2 and result2.captureInfo then
						local creationSessionId = HttpService:GenerateGUID(false)
						dispatch(StartMomentsCreationFlow(result2.captureInfo, creationSessionId))
						analytics.fireEvent(EventNames.XExpMomentCreationStarted, {
							creationSessionId = creationSessionId,
							source = if FFlagCapturesCarouselMomentsButton then captures else nil,
						})
					end
					analytics.fireEvent(EventNames.CapturesCreateMomentToastButtonActivated)
				end,
				iconAction = if v2 then v2
					elseif FFlagCapturesInExpMomentsToastDownloadButton then {
						icon = IconName.ArrowDownToLine,
						onActivated = function()
							if result2 and result2.captureInfo then
								getSaveToStoragePermission({ result2.captureInfo }, nil, dispatch)
							end
							analytics.fireEvent(EventNames.CapturesCreateMomentToastDownloadActivated)
						end,
					}
					else nil,

				onDismissed = function()
					dispatch(ToastVanished())
				end,
				duration = result4.duration,
				show = not result3,
			})
		elseif result == CapturesToastType.MomentProcessing then
			return React.createElement(ToastController, {
				title = callback("momentProcessingTitle"),
				text = callback("momentProcessingDescription"),
				icon = "icons/brands/moments_large",
				onDismissed = function()
					dispatch(ToastVanished())
				end,
				duration = result4.duration,
				show = not result3,
			})
		elseif result == CapturesToastType.MomentFailed then
			return React.createElement(React.Fragment, {}, {
				[result] = React.createElement(ToastController, {
					title = callback("momentFailedTitle"),
					text = callback("momentFailedDescription"),
					icon = "icons/brands/moments_large",
					onDismissed = function()
						dispatch(ToastVanished())
					end,
					duration = result4.duration,
					show = not result3,
				}),
			})
		end
		return React.createElement(React.Fragment, {}, {
			[result] = React.createElement(Toast, {
				duration = result4.duration,
				show = not result3,
				toastContent = if FFlagCapturesOmitToastContentDuration and v then v else result4,
			}),
		})
	end

	return React.createElement(React.Fragment, {}, {
		[result] = React.createElement(Toast, {
			duration = result4.duration,
			show = not result3,
			toastContent = if FFlagCapturesOmitToastContentDuration and v then v else result4,
		}),
	})
end

if FFlagCapturesInExpMomentsToastShareButton then
	local CapturesPolicy = require(Package.App.CapturesPolicy)
	fn = CapturesPolicy.connect(function(p)
		return { enableShareCaptureCTA = p.enableShareCaptureCTA() }
	end)(fn)
end

return fn