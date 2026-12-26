local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")

local SduiSharedContent = script:FindFirstAncestor("SduiSharedContent")
local parent = SduiSharedContent.Parent

local DiscoveryAnalytics = require(parent.DiscoveryAnalytics)

local default = require(parent.ExternalContentSharingProtocol).ExternalContentSharingProtocol.default
local Foundation = require(parent.Foundation)
local HttpRequest = require(parent.HttpRequest)
local Promise = require(parent.Promise)
local SduiCoreSystem = require(parent.SduiCoreSystem)
local UrlBuilder = require(parent.UrlBuilder)

local SduiActionType = SduiCoreSystem.SduiActionType
local SduiErrorType = SduiCoreSystem.SduiErrors.SduiErrorType
local getActionTelemetryFieldValue = SduiCoreSystem.getActionTelemetryFieldValue
local SduiSharedUtilities = require(parent.SduiSharedUtilities)
local getSduiPageEntrySnackbarStore = SduiSharedUtilities.getSduiPageEntrySnackbarStore
local requestTemplateImage = SduiSharedUtilities.requestTemplateImage
local isImageShareInProgress = SduiSharedUtilities.isImageShareInProgress
local ImageShareError = SduiSharedUtilities.ImageShareError
local UrlBase = UrlBuilder.UrlBase
local urlBuilder = UrlBuilder.UrlBuilder

local gameCopyExperienceLink = DiscoveryAnalytics.Events.gameCopyExperienceLink
local gameShareExperienceLink = DiscoveryAnalytics.Events.gameShareExperienceLink

local FFlagLuaAppAddUniverseIdToEngagementEvents = require(parent.SharedFlags).FFlagLuaAppAddUniverseIdToEngagementEvents
local FFlagSduiImageShare = require(parent.SharedFlags).FFlagSduiImageShare
local FFlagSduiImageShareLinkFallback = require(parent.SharedFlags).FFlagSduiImageShareLinkFallback
local defineFastInt = game:DefineFastInt("SduiImageShareLinkTimeoutSeconds", 10)
local FFlagSduiImageShareFunnelTelemetry = require(parent.SharedFlags).FFlagSduiImageShareFunnelTelemetry
local createImageShareFunnel = require(SduiSharedContent.Analytics.createImageShareFunnel)
local isDesktopPlatform = require(script.Parent.isDesktopPlatform)

local clamped = math.max(defineFastInt, 1)

local function logExperienceDetailsShareAnalytics(
	placeId: string,
	ctx: string,
	linkId: string?,
	stamp: string?,
	p: string?
)
	local localPlayer = Players.LocalPlayer
	if not localPlayer then
		return
	end
	local userId = tostring(localPlayer.UserId)

	if isDesktopPlatform() then
		gameCopyExperienceLink({
			ctx = ctx,
			uid = userId,
			placeId = placeId,
			stamp = stamp,
			targetId = if FFlagLuaAppAddUniverseIdToEngagementEvents then p else nil,
		}, ctx)
	else
		gameShareExperienceLink({
			ctx = ctx,
			uid = userId,
			placeId = placeId,
			shortShareLinkFailed = linkId == nil,
			shareToAppsflyer = true,
			stamp = stamp,
			linkId = linkId,
			targetId = if FFlagLuaAppAddUniverseIdToEngagementEvents then p else nil,
		}, ctx)
	end
end

local function fetchLandingPageShareUrl(linkType: string, linkData)
	local result = urlBuilder.new({
		base = UrlBase.APIS,
		path = "deeplinks/v2/get-or-create-static",
	})()

	local page = linkData.page
	if type(page) ~= "string" or page == "" then
		return Promise.reject(`Missing page in linkData (linkType={linkType})`)
	end
	local postBody = HttpService:JSONEncode({
		linkType = 9,
		targetId = page,
		customData = HttpService:JSONEncode(linkData),
	})

	local config = HttpRequest.config({
		requestFunction = function(p: string, p2: string, p3)
			return HttpRequest.requestFunctions.RequestInternal(p, p2, p3)
		end,
	})

	return config(result, "POST", { postBody = postBody }):andThen(function(p)
		local responseBody = p.responseBody or p.result
		if responseBody and typeof(responseBody.link) == "string" then
			return responseBody.link
		end
		error("Share link response missing link")
	end)
end

local function fetchShareLinkId(linkType: string, linkData)
	local result = urlBuilder.new({
		base = UrlBase.APIS,
		path = "sharelinks/v1/get-or-create-link",
	})()

	local postBody = HttpService:JSONEncode({
		linkType = linkType,
		data = HttpService:JSONEncode(linkData),
	})

	local config = HttpRequest.config({
		requestFunction = function(p: string, p2: string, p3)
			return HttpRequest.requestFunctions.RequestInternal(p, p2, p3)
		end,
	})

	return config(result, "POST", { postBody = postBody }):andThen(function(p)
		local responseBody = p.responseBody or p.result
		if responseBody and responseBody.linkId then
			return responseBody.linkId
		end
		error("Share link response missing linkId")
	end)
end

local function fetchShortShareUrl(linkType: string, linkData, callback) -- 1 equivalent call inferred from this helper
	return fetchShareLinkId(linkType, linkData):andThen(function(linkId: string)
		local unixTimestampMillis = tostring(DateTime.now().UnixTimestampMillis)
		if callback then
			callback(linkId, unixTimestampMillis)
		end
		return urlBuilder.sharelinks.shortUrl({
			linkId = linkId,
			type = linkType,
			stamp = unixTimestampMillis,
		})
	end)
end

local function resolveShareUrl(shareLinkData)
	local linkType = shareLinkData.linkType
	if linkType ~= nil then
		local linkData = shareLinkData.linkData
		if linkData == nil then
			return Promise.reject(`Missing linkData in ShareLinkFetchData (linkType={linkType})`)
		end
		if linkType == "LandingPage" then
			return fetchLandingPageShareUrl(linkType, linkData)
		end
		return fetchShortShareUrl(linkType, linkData)
	end
	return Promise.resolve(shareLinkData.url)
end

local function reportShareFailure(message, entryPointKey: string?, data)
	data.dependencies.logger.reportError(SduiErrorType.FailedToExecuteAction, {
		name = SduiActionType.Share,
		message = tostring(message),
	}, data.appPage)
	if entryPointKey then
		local title = data.dependencies.localization:Format("Feature.Toast.NetworkingError.SomethingIsWrong")
		getSduiPageEntrySnackbarStore().show(entryPointKey, {
			title = title,
			icon = Foundation.Enums.IconName.TriangleExclamation,
		})
	end
end

local function shareEntryImage(configKey: string, template: string, shareLinkData, entryPointKey: string?, data, p)
	if isImageShareInProgress() then
		return
	end

	local imageShareFunnel = if FFlagSduiImageShareFunnelTelemetry
		then createImageShareFunnel({
			configKey = configKey,
			template = template,
			linkType = shareLinkData.linkType or shareLinkData.url ~= nil and "Url" or "None",
		})
		else nil

	local shareUrl = resolveShareUrl(shareLinkData)
	if FFlagSduiImageShareFunnelTelemetry and imageShareFunnel then
		shareUrl = shareUrl:andThen(function(p: string?): string?
			imageShareFunnel.linkSettled(p ~= nil and "Resolved" or "None")
			return p
		end)
	end

	local holdSpinnerUntil = shareUrl:timeout(clamped, "Share link timed out"):catch(function(err)
		if FFlagSduiImageShareFunnelTelemetry and imageShareFunnel then
			imageShareFunnel.linkSettled(err == "Share link timed out" and "TimedOut" or "Failed")
		end
		data.dependencies.logger.reportError(SduiErrorType.FailedToExecuteAction, {
			name = SduiActionType.Share,
			message = `Share link failed open: {tostring(err)}`,
		}, data.appPage)
		return nil
	end)

	local templateImage = requestTemplateImage(configKey, template, {
		captureBackgroundColor = p.captureBackgroundColor,
		captureBackgroundImage = p.captureBackgroundImage,

		holdSpinnerUntil = holdSpinnerUntil,
		holdSpinnerOnFailure = if FFlagSduiImageShareLinkFallback then true else nil,
		onRendered =
			if FFlagSduiImageShareFunnelTelemetry and imageShareFunnel then imageShareFunnel.cardLoaded else nil,
		onCaptured =
			if FFlagSduiImageShareFunnelTelemetry and imageShareFunnel then imageShareFunnel.screenshotCaptured else nil,
	})

	if FFlagSduiImageShareLinkFallback then
		templateImage:andThen(function(image: string)
			return holdSpinnerUntil:andThen(function(url: string?)
				if FFlagSduiImageShareFunnelTelemetry and imageShareFunnel then
					imageShareFunnel.shareSheetRequested("Image", url ~= nil)
				end
				default:shareImage({
					context = shareLinkData.shareUrlContext or "",
					image = image,
					url = url,
				})
			end)
		end, function(message)
			local reason = ImageShareError.getReason(message)

			if reason == ImageShareError.Reason.Cancelled then
				holdSpinnerUntil:cancel()
				if FFlagSduiImageShareFunnelTelemetry and imageShareFunnel then
					imageShareFunnel.aborted(reason)
				end
				return
			end

			return holdSpinnerUntil:andThen(function(url: string?)
				if url == nil then
					if FFlagSduiImageShareFunnelTelemetry and imageShareFunnel then
						imageShareFunnel.aborted(reason)
					end
					reportShareFailure(message, entryPointKey, data)
					return
				end
				data.dependencies.logger.reportError(SduiErrorType.FailedToExecuteAction, {
					name = SduiActionType.Share,
					message = `Image capture failed, sharing the link: {tostring(message)}`,
				}, data.appPage)
				if FFlagSduiImageShareFunnelTelemetry and imageShareFunnel then
					imageShareFunnel.shareSheetRequested("Link", true, reason)
				end
				default:shareUrl({
					context = shareLinkData.shareUrlContext or "",
					url = url,
				})
				if isDesktopPlatform() and entryPointKey then
					getSduiPageEntrySnackbarStore().show(entryPointKey, {
						title = data.dependencies.localization:Format(
							"Feature.GameDetails.Toast.LinkCopied"
						),
						icon = Foundation.Enums.IconName.CircleCheck,
					})
				end
			end)
		end)
			:catch(function(message)
				reportShareFailure(message, entryPointKey, data)
			end)
	else
		Promise.all({ templateImage, holdSpinnerUntil }):andThen(function(list)
			local image = list[1]
			local url = list[2]
			if FFlagSduiImageShareFunnelTelemetry and imageShareFunnel then
				imageShareFunnel.shareSheetRequested("Image", url ~= nil)
			end
			default:shareImage({
				context = shareLinkData.shareUrlContext or "",
				image = image,
				url = url,
			})
		end)
			:catch(function(message)
				local text = tostring(message)

				if
					string.find(text, "PageEntryImageShare was cancelled", 1, true) ~= nil
					or string.find(text, "PageEntryImageShare was unmounted", 1, true) ~= nil
					or string.find(text, "The screenshot was cancelled", 1, true) ~= nil
				then
					if FFlagSduiImageShareFunnelTelemetry and imageShareFunnel then
						imageShareFunnel.aborted(ImageShareError.Reason.Cancelled)
					end
					return
				end
				if FFlagSduiImageShareFunnelTelemetry and imageShareFunnel then
					imageShareFunnel.aborted(ImageShareError.getReason(message))
				end
				reportShareFailure(message, entryPointKey, data)
			end)
	end
end

local function SduiShareAction(p, p2, data)
	local actionParams = p and p.actionParams or nil
	if actionParams == nil then
		data.dependencies.logger.reportError(SduiErrorType.InvalidActionParams, {
			name = SduiActionType.Share,
			message = "Missing actionParams",
		}, data.appPage)
		return
	end

	local shareLinkData = actionParams.shareLinkData or {}
	local entryPointKey = actionParams.entryPointKey or nil
	local shareUrlContext = shareLinkData.shareUrlContext or ""

	local imageShareTemplate = actionParams.imageShareTemplate
	local configKey = data.configKey

	if
		FFlagSduiImageShare
		and configKey ~= nil
		and typeof(imageShareTemplate) == "string"
		and imageShareTemplate ~= ""
	then
		local captureBackgroundColor = actionParams.captureBackgroundColor
		local captureBackgroundColor2
		if typeof(captureBackgroundColor) == "Color3" then
			captureBackgroundColor2 = captureBackgroundColor
		elseif typeof(captureBackgroundColor) == "table" then
			captureBackgroundColor2 = captureBackgroundColor.Color3
		end

		local captureBackgroundImage = actionParams.captureBackgroundImage
		shareEntryImage(configKey, imageShareTemplate, shareLinkData, entryPointKey, data, {
			captureBackgroundColor = captureBackgroundColor2,
			captureBackgroundImage = if type(captureBackgroundImage) == "string" and captureBackgroundImage ~= ""
				then captureBackgroundImage
				else nil,
		})

		return
	end
	local hasLinkType = shareLinkData.linkType ~= nil

	local v
	local v2
	local stamp

	if hasLinkType then
		local linkType = shareLinkData.linkType

		local linkData = shareLinkData.linkData

		if linkData == nil then
			v = Promise.reject(`Missing linkData in ShareLinkFetchData (linkType={linkType})`)
		elseif FFlagSduiImageShare and linkType == "LandingPage" then
			v = fetchLandingPageShareUrl(linkType, linkData)
		elseif FFlagSduiImageShare then
			v = fetchShortShareUrl(linkType, linkData, function(a: string, b: string) -- inferred equivalent call
				v2 = a
				stamp = b
			end)
		else
			v = fetchShareLinkId(linkType, linkData):andThen(function(linkId: string)
				v2 = linkId
				stamp = tostring(DateTime.now().UnixTimestampMillis)
				return urlBuilder.sharelinks.shortUrl({
					linkId = linkId,
					type = linkType,
					stamp = stamp,
				})
			end)
		end
	else
		local url = shareLinkData.url
		if url == nil then
			v = Promise.reject("Missing url in shareLinkData")
		else
			v = Promise.resolve(url)
		end
	end

	v:andThen(function(url: string)
		default:shareUrl({
			context = shareUrlContext,
			url = url,
		})

		local desktopPlatform = isDesktopPlatform()

		if desktopPlatform and entryPointKey then
			local title = data.dependencies.localization:Format("Feature.GameDetails.Toast.LinkCopied")
			getSduiPageEntrySnackbarStore().show(entryPointKey, {
				title = title,
				icon = Foundation.Enums.IconName.CircleCheck,
			})
		end

		if shareLinkData.linkType == "ExperienceDetails" then
			local actionTelemetryFieldValue = getActionTelemetryFieldValue(p, p2, "rootPlaceId")
				or getActionTelemetryFieldValue(p, p2, "placeId")
			if actionTelemetryFieldValue ~= nil then
				local actionTelemetryFieldValue2 = getActionTelemetryFieldValue(p, p2, "ctx")
					or "ExperienceDetailsShare"

				if FFlagLuaAppAddUniverseIdToEngagementEvents then
					local actionTelemetryFieldValue3 = getActionTelemetryFieldValue(p, p2, "universeId")
					if actionTelemetryFieldValue3 == nil and type(shareLinkData.linkData) == "table" then
						actionTelemetryFieldValue3 = shareLinkData.linkData.universeId
					end
					logExperienceDetailsShareAnalytics(
						tostring(actionTelemetryFieldValue),
						actionTelemetryFieldValue2,
						v2,
						stamp,
						if actionTelemetryFieldValue3 ~= nil then tostring(actionTelemetryFieldValue3) else nil
					)
				else
					logExperienceDetailsShareAnalytics(
						tostring(actionTelemetryFieldValue),
						actionTelemetryFieldValue2,
						v2,
						stamp
					)
				end
			end
		end
	end)
		:catch(function(message)
			if FFlagSduiImageShare then
				reportShareFailure(message, entryPointKey, data)
			else
				data.dependencies.logger.reportError(SduiErrorType.FailedToExecuteAction, {
					name = SduiActionType.Share,
					message = tostring(message),
				}, data.appPage)
				if entryPointKey then
					local title = data.dependencies.localization:Format("Feature.Toast.NetworkingError.SomethingIsWrong")
					getSduiPageEntrySnackbarStore().show(entryPointKey, {
						title = title,
						icon = Foundation.Enums.IconName.TriangleExclamation,
					})
				end
			end
		end)
end

return SduiShareAction