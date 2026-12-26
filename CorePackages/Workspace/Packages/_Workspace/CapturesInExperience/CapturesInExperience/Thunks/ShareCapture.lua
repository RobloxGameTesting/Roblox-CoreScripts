local Package = script.Parent.Parent
local parent = Package.Parent

local CaptureService = game:GetService("CaptureService")
local LocalizationService = game:GetService("LocalizationService")

local default = require(parent.ExternalContentSharingProtocol).ExternalContentSharingProtocol.default
local Localization = require(parent.RobloxAppLocales).Localization
local SocialStopwatch = require(parent.SocialStopwatch)

local CaptureType = require(Package.Enums.CaptureType)
local Constants = require(Package.Constants)
local ServerType = require(Package.Enums.ServerType)
local EventNames = require(Package.Analytics.EventNames)
local ExternalShareSourceType = require(Package.Enums.ExternalShareSourceType)
local FireEvent = require(Package.Analytics.FireEvent)
local getPlaceIdFromCapture = require(Package.Utils.getPlaceIdFromCapture)
local Networking = require(Package.App.Networking)
local Types = require(Package.Types)

local FFlagUseRbxstorageInGallery = require(Package.Flags.FFlagUseRbxstorageInGallery)

local FFlagEnableCapturesGalleryRetrievalCoreScript = require(Package.Flags.FFlagEnableCapturesGalleryRetrievalCoreScript)

local FFlagCapturesInExpMomentsToastShareButton = require(Package.Flags.FFlagCapturesInExpMomentsToastShareButton)

if FFlagCapturesInExpMomentsToastShareButton then
	CaptureService = require(Package.Services.CaptureService)
end

local ShareLinksNetworking = Networking.ShareLinksNetworking
local ShareLinksRodux = Networking.ShareLinksRodux

local LinkType = ShareLinksRodux.Enums.LinkType

local localization = Localization.new(LocalizationService.RobloxLocaleId)

local function shareImage(image: string, url: string?)
	if not default then
		return
	end

	assert(default ~= nil, "ExternalContentSharingProtocol is required")

	default:shareImage({
		context = Constants.CapturesContext,
		image = image,
		shareSheetTitle = localization:Format("Feature.Captures.Action.ShareYourCapture"),
		url = url,
	})
end

local function shareVideo(video: string, url: string?)
	if not default then
		return
	end

	assert(default ~= nil, "ExternalContentSharingProtocol is required")

	default:shareVideo({
		context = Constants.CapturesContext,
		shareSheetTitle = localization:Format("Feature.Captures.Action.ShareYourCapture"),
		url = url,
		video = video,
	})
end

local function shareCapture(data, url: string?)
	if
		FFlagCapturesInExpMomentsToastShareButton
		and not FFlagEnableCapturesGalleryRetrievalCoreScript
		and typeof(data) ~= "table"
	then
		if data.CaptureType == Enum.CaptureType.Video then
			local video = CaptureService:PreVideoCaptureShared(data)
			shareVideo(video, url)
			CaptureService:OnVideoCaptureShared(data)
		else
			local image = CaptureService:PreCaptureShared(data)
			shareImage(image, url)
			CaptureService:OnCaptureShared(image)
		end
		return
	end

	if FFlagEnableCapturesGalleryRetrievalCoreScript and data.CaptureTime ~= nil then
		local preCaptureShared = CaptureService:PreCaptureShared(data)
		if data.CaptureType == Enum.CaptureType.Video then
			shareVideo(preCaptureShared, url)
		else
			shareImage(preCaptureShared, url)
		end
		CaptureService:OnCaptureObjectShared(data)
	elseif FFlagUseRbxstorageInGallery and data.type == CaptureType.Video then
		local video = CaptureService:PreVideoCaptureShared(data.videoCapture)
		shareVideo(video, url)
		CaptureService:OnVideoCaptureShared(data.videoCapture)
	else
		shareImage(data.filePath, url)
		CaptureService:OnCaptureShared(data.filePath)
	end
end

local function sendShareLatencyEvent(externalShareSource) -- 3 equivalent calls inferred from this helper
	local result = SocialStopwatch.Stopwatch.stop(SocialStopwatch.Events.CaptureShared)
	FireEvent(EventNames.CapturesShareLatency, {
		statValue = if result then result.timeElapsed else nil,
		externalShareSource = externalShareSource,
	})
end

return function(data, externalShareSource, launchData: string?)
	return function(object)
		local serverType = object:getState().ServerType
		local isStandardServer = serverType == ServerType.StandardServer

		local v = FFlagCapturesInExpMomentsToastShareButton
			and not FFlagEnableCapturesGalleryRetrievalCoreScript
			and typeof(data) ~= "table"

		local isVideo
		if FFlagEnableCapturesGalleryRetrievalCoreScript or v then
			isVideo = data.CaptureType == Enum.CaptureType.Video
		else
			isVideo = data.type == CaptureType.Video
		end

		if not isStandardServer then
			shareCapture(data)
			FireEvent(EventNames.CapturesShareFromNonStandardServer)
			sendShareLatencyEvent(externalShareSource) -- inferred equivalent call
			return
		end

		local jobId
		local placeId = game.PlaceId

		local placeId2
		if v then
			placeId2 = data.SourcePlaceId
		elseif isVideo then
			placeId2 = if FFlagEnableCapturesGalleryRetrievalCoreScript
				then data.SourcePlaceId
				else data.videoCapture.SourcePlaceId
		else
			placeId2 = getPlaceIdFromCapture(data)
		end
		if placeId == placeId2 then
			jobId = game.JobId
		end

		local v2 = {
			instanceId = jobId,
			launchData = launchData,
			linkType = LinkType.ScreenshotInvite.rawValue(),
			placeId = placeId2,
		}

		object:dispatch(ShareLinksNetworking.GenerateLink.API(v2))
			:andThen(function(p)
				local shortUrl = p.responseBody.shortUrl
				shareCapture(data, shortUrl)
				sendShareLatencyEvent(externalShareSource) -- inferred equivalent call
			end)
			:catch(function(err)
				warn("GenerateLink failed with error:", err)

				FireEvent(EventNames.ShareCaptureGenerateLinkFailed, { httpError = err.HttpError })

				shareCapture(data)
				sendShareLatencyEvent(externalShareSource) -- inferred equivalent call
			end)
	end
end