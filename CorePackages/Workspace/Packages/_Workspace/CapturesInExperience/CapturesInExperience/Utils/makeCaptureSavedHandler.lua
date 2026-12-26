local Package = script.Parent.Parent
local parent = Package.Parent

local SocialStopwatch = require(parent.SocialStopwatch)

local CapturesPolicy = require(Package.App.CapturesPolicy)
local CheckMomentsEligibility = require(Package.Thunks.CheckMomentsEligibility)
local CapturesToastType = require(Package.Enums.CapturesToastType)
local Constants = require(Package.Constants)
local EventNames = require(Package.Analytics.EventNames)
local RetrieveCaptures = require(Package.Thunks.RetrieveCaptures)
local ToastTriggered = require(Package.Actions.ToastTriggered)
local TriggerSourceType = require(Package.Enums.TriggerSourceType)
local Types = require(Package.Types)
local WaitForMomentsEligibility = require(Package.Thunks.WaitForMomentsEligibility)

local captureGenerations = require(Package.Utils.captureGenerations)
local fetchCapturesFromGallery = require(Package.Utils.fetchCapturesFromGallery)
local GetLatestCaptureStore = require(Package.Stores.GetLatestCaptureStore)
local findMatchingCapture = require(Package.Utils.findMatchingCapture)
local getCaptureObject = require(Package.Utils.getCaptureObject)
local pendingCaptureToastAction = require(Package.Utils.pendingCaptureToastAction)
local waitForFlashOverlay = require(Package.Utils.waitForFlashOverlay)

local SharedFlags = require(parent.SharedFlags)
local FFlagBuildExperienceInGameCaptureToChat = SharedFlags.FFlagBuildExperienceInGameCaptureToChat
local FFlagBuildExperienceInGameShellComposer = SharedFlags.FFlagBuildExperienceInGameShellComposer
local getMomentsCapabilities = require(parent.MomentsCommon).Stores.GetMomentsCapabilities

local FFlagCapturesControlsGalleryButton = require(Package.Flags.FFlagCapturesControlsGalleryButton)

local FIntCapturesControlsGalleryThumbnailSeconds = require(Package.Flags.FIntCapturesControlsGalleryThumbnailSeconds)
local FFlagCreateMomentsToast = require(Package.Flags.FFlagCreateMomentsToast)
local FFlagMomentsCaptureEndIxpEnabled = require(Package.Flags.FFlagMomentsCaptureEndIxpEnabled)

local FFlagCapturesInExpMomentsEligibilityRetry = require(Package.Flags.FFlagCapturesInExpMomentsEligibilityRetry)

local FFlagCapturesInExpLazyMomentsEligibility = require(Package.Flags.FFlagCapturesInExpLazyMomentsEligibility)

local FIntMomentsInExperienceMinCaptureSeconds = require(Package.Flags.FIntMomentsInExperienceMinCaptureSeconds)
local FFlagCapturesLogCaptureCreated = require(Package.Flags.FFlagCapturesLogCaptureCreated)

local CaptureType = require(Package.Enums.CaptureType)

local FFlagEnableCapturesGalleryRetrievalCoreScript = require(Package.Flags.FFlagEnableCapturesGalleryRetrievalCoreScript)

local captureServiceEnableXExperiencePostingApis = game:GetEngineFeature("CaptureServiceEnableXExperiencePostingApis")

local function triggerDefaultToast(object, flag: boolean, captureInfo, isVideo: boolean, callback)
	if flag then
		object:dispatch(ToastTriggered(CapturesToastType.CaptureTaken, { captureInfo = captureInfo }))
	else
		object:dispatch(ToastTriggered(CapturesToastType.ViewCapture))
	end

	if isVideo then
		callback(EventNames.CapturesVideoShareToastViewed)
	end

	callback(EventNames.CapturesShareToastViewed)
end

local function makeCaptureSavedHandler(object, _, callback)
	local function waitForSavedCaptureEligibility(gameId: number, p: number?)
		local latestScreenshot = captureGenerations.getLatestScreenshot()
		local entry = object:getState()[Constants.RoduxKey]
		local toast = entry.Toast
		local result = object:dispatch(
			(WaitForMomentsEligibility(gameId, Constants.MomentsEligibilityTimeout, p))
		)

		if captureGenerations.getLatestScreenshot() ~= latestScreenshot then
			return false, result
		end

		local entry2 = object:getState()[Constants.RoduxKey]
		local v = entry2.Carousel.IsOpen and not entry.Carousel.IsOpen
		local v2 = entry.IsActive and not entry2.IsActive
		if v or v2 then
			return false, result
		end

		local toast2 = entry2.Toast
		if toast2 ~= toast and toast2.ToastType ~= CapturesToastType.None and not toast2.IsDismissed then
			return false, result
		end

		return true, result
	end

	local function captureSavedHandler(captureInfo, triggerSource)
		local isVideo
		if FFlagEnableCapturesGalleryRetrievalCoreScript then
			isVideo = captureInfo.CaptureType == Enum.CaptureType.Video
		else
			isVideo = captureInfo.type == CaptureType.Video
		end

		local result
		if FFlagCapturesInExpLazyMomentsEligibility and triggerSource == TriggerSourceType.UserSave then
			result = captureGenerations.takeExpectedSave(isVideo)
		end

		if FFlagCapturesLogCaptureCreated then
			callback(EventNames.CapturesCaptureCreated, {
				captureType = if isVideo then CaptureType.Video else CaptureType.Screenshot,
				triggerSource = triggerSource,
			})
		end

		if triggerSource == TriggerSourceType.UserSave and not isVideo then
			local result2 = SocialStopwatch.Stopwatch.stop(SocialStopwatch.Events.CaptureTaken)
			callback(EventNames.CapturesEntrypointLatency, {
				statValue = if result2 then result2.timeElapsed else nil,
			})
		end

		object:dispatch(RetrieveCaptures())
		waitForFlashOverlay(object)

		if
			FFlagCapturesControlsGalleryButton
			and triggerSource == TriggerSourceType.UserSave
			and not object:getState()[Constants.RoduxKey].IsMenuOpen
		then
			local latestCaptureStore = GetLatestCaptureStore(false)
			local captureObject = getCaptureObject(captureInfo)

			local filePath = if typeof(captureInfo) == "table" then captureInfo.filePath else nil

			latestCaptureStore.setLatestCapture(captureObject, filePath)

			task.delay(FIntCapturesControlsGalleryThumbnailSeconds, function()
				if latestCaptureStore.getLatestCapture(false) == captureObject then
					latestCaptureStore.clearLatestCapture()
				end
			end)
		end

		if FFlagBuildExperienceInGameCaptureToChat and triggerSource == TriggerSourceType.UserSave then
			local toastAction = pendingCaptureToastAction.consume()
			local captureObject = if toastAction then getCaptureObject(captureInfo) else nil

			if
				FFlagBuildExperienceInGameShellComposer
				and captureObject ~= nil
				and toastAction ~= nil
				and toastAction.autoActivate == true
			then
				toastAction.onActivated(captureObject)
				return
			end
			if captureObject ~= nil then
				object:dispatch(ToastTriggered(CapturesToastType.CaptureTakenWithAction, {
					captureInfo = captureObject,
					toastAction = toastAction,
				}))
				return
			end
		end

		if triggerSource == TriggerSourceType.PromptedShare then
			return
		end

		local result2 = CapturesPolicy.PolicyImplementation.read()
		local v = if result2 then CapturesPolicy.Mapper(result2).enableShareCaptureCTA() else false

		local captureObject = getCaptureObject(captureInfo)

		local flag = false
		local gameId = if FFlagCreateMomentsToast then game.GameId else nil
		local canCreateMoments = getMomentsCapabilities(false).getCanCreateMoments(false)

		if FFlagCreateMomentsToast and captureServiceEnableXExperiencePostingApis and canCreateMoments then
			local isVideo2 = captureObject ~= nil and captureObject.CaptureType == Enum.CaptureType.Video
			local timeLength = if isVideo2 then captureObject.TimeLength else nil
			flag = captureObject ~= nil
				and (
					not isVideo2
					or type(timeLength) == "number" and timeLength >= FIntMomentsInExperienceMinCaptureSeconds
				)
		end

		if
			FFlagMomentsCaptureEndIxpEnabled
			and FFlagCapturesInExpMomentsEligibilityRetry
			and not FFlagCreateMomentsToast
			and not FFlagCapturesInExpLazyMomentsEligibility
		then
			object:dispatch((CheckMomentsEligibility(game.GameId)))
		end

		if not flag or gameId == nil then
			triggerDefaultToast(object, v, captureInfo, isVideo, callback)
			return
		end

		if FFlagCapturesInExpLazyMomentsEligibility then
			local success, result3 = waitForSavedCaptureEligibility(gameId, result)
			if not success then
				return
			end

			if not result3 or not getMomentsCapabilities(false).getCanCreateMoments(false) then
				triggerDefaultToast(object, v, captureInfo, isVideo, callback)
				return
			end
		elseif FFlagCapturesInExpMomentsEligibilityRetry then
			object:dispatch((CheckMomentsEligibility(gameId)))
		end

		local flag2 = object:getState()[Constants.RoduxKey].MomentsEligibility.byUniverseId[gameId] == true

		if flag2 then
			local captureInfo2 = captureObject
			if FFlagCreateMomentsToast and captureObject then
				local capturesFromGallery = fetchCapturesFromGallery()
				local matchingCapture = findMatchingCapture(capturesFromGallery, captureObject)
				captureInfo2 = matchingCapture or captureObject
			end

			object:dispatch(ToastTriggered(CapturesToastType.CaptureTakenWithMomentsCTA, {
				captureInfo = captureInfo2,
			}))
			callback(EventNames.CapturesCreateMomentToastViewed)
		else
			triggerDefaultToast(object, v, captureInfo, isVideo, callback)
		end
	end

	return captureSavedHandler
end

return makeCaptureSavedHandler