local ServerDrivenUi = script:FindFirstAncestor("ServerDrivenUi")
local parent = ServerDrivenUi.Parent

local React = require(parent.React)
local RoactUtils = require(parent.RoactUtils)
local UniversalAppPolicy = require(parent.UniversalAppPolicy)

local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")

local default = require(parent.ExternalContentSharingProtocol).ExternalContentSharingProtocol.default
local UrlBuilder = require(parent.UrlBuilder)
local RobloxAppEnums = require(parent.RobloxAppEnums)
local NavigationRodux = require(parent.NavigationRodux)
local ToastRodux = require(parent.ToastRodux)
local HttpRequest = require(parent.HttpRequest)
local LuauPolyfill = require(parent.LuauPolyfill)
local DiscoveryAnalytics = require(parent.DiscoveryAnalytics)
local DiscoveryUtils = require(parent.DiscoveryUtils)

local useDispatch = RoactUtils.Hooks.RoactRodux.useDispatch
local useAppPolicy = UniversalAppPolicy.useAppPolicy

local urlBuilder = UrlBuilder.UrlBuilder
local UrlBase = UrlBuilder.UrlBase
local AppPage = RobloxAppEnums.AppPage
local NavigateDown = NavigationRodux.Thunks.NavigateDown
local FFlagSignalsNavP3Dispatch = require(parent.SharedFlags).FFlagSignalsNavP3Dispatch

local navigationCommands =
	if FFlagSignalsNavP3Dispatch then require(parent.RobloxAppNavigation).NavigationCommands else nil

local ToastType = ToastRodux.Enums.ToastType
local SetCurrentToastMessage = ToastRodux.Actions.SetCurrentToastMessage
local gameCopyExperienceLink = DiscoveryAnalytics.Events.gameCopyExperienceLink
local gameShareExperienceLink = DiscoveryAnalytics.Events.gameShareExperienceLink
local logResponseError = DiscoveryUtils.logResponseError
local DiscoveryEventErrorLogger = DiscoveryUtils.DiscoveryEventErrorLogger

local FFlagLuaAppAddUniverseIdToEngagementEvents = require(parent.SharedFlags).FFlagLuaAppAddUniverseIdToEngagementEvents

local function fetchShareLinkId(universeId: string)
	local result = urlBuilder.new({
		base = UrlBase.APIS,
		path = "sharelinks/v1/get-or-create-link",
	})()

	local v = {
		linkType = "ExperienceDetails",
		data = { universeId = universeId },
	}
	local data = HttpService:JSONEncode(v.data)
	local postBody = HttpService:JSONEncode({
		linkType = v.linkType,
		data = data,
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
		DiscoveryEventErrorLogger.reportError("FetchShareLinkIdInvalidResponse", "Share link response missing linkId", {
			universeId = universeId,
			responseBody = p.responseBody or p.result,
		})
		error("Failed to fetch share link id")
	end)
		:catch(function(err)
			local statusCode = if type(err) == "table" and err.StatusCode then err.StatusCode else nil
			logResponseError("sharelinks/v1/get-or-create-link", { StatusCode = statusCode })
			DiscoveryEventErrorLogger.reportError("FetchShareLinkIdFailed", "Failed to fetch share link id", {
				universeId = universeId,
				statusCode = statusCode,
				error = tostring(err),
			})
			error(err)
		end)
end

local function generateExperienceDetailsShareLinkUrl(linkId: string?, universeId: string, placeId: string) -- 1 equivalent call inferred from this helper
	local v
	local unixTimestampMillis
	if linkId then
		unixTimestampMillis = tostring(DateTime.now().UnixTimestampMillis)
		v = urlBuilder.sharelinks.shortUrl({
			linkId = linkId,
			type = "ExperienceDetails",
			stamp = unixTimestampMillis,
		})
	else
		v = urlBuilder.game.info.appsflyer({
			universeId = universeId,
			placeId = placeId,
		})
	end
	return v, unixTimestampMillis
end

local function handleCopyLink(universeId: string, placeId: string, ctx: string, dispatch)
	fetchShareLinkId(universeId)
		:andThen(function(linkId)
			local url, stamp = generateExperienceDetailsShareLinkUrl(linkId, universeId, placeId)

			gameCopyExperienceLink({
				ctx = ctx,
				uid = tostring(Players.LocalPlayer and Players.LocalPlayer.UserId),
				placeId = placeId,
				stamp = stamp,
				targetId = if FFlagLuaAppAddUniverseIdToEngagementEvents then universeId else nil,
			}, ctx)

			default:shareUrl({
				context = "GameDetailsMoreWebURL",
				url = url,
			})

			dispatch(SetCurrentToastMessage({
				toastMessage = "Feature.GameDetails.Toast.LinkCopied",
				toastType = ToastType.SuccessConfirmation,
			}))
		end)
		:catch(function(_)
			dispatch(SetCurrentToastMessage({
				toastMessage = "Feature.Toast.NetworkingError.SomethingIsWrong",
				toastType = ToastType.NetworkingError,
			}))
		end)
end

local function useExperienceDetailsShare(universeId: string, placeId: string?, ctx: string)
	local dispatch = useDispatch()
	local appPolicy = useAppPolicy(function(p)
		return p.shouldShareToAccountProvider()
	end)

	return React.useCallback(function()
		if not placeId then
			return
		end

		if not appPolicy then
			handleCopyLink(universeId, placeId, ctx, dispatch)
			return
		end

		if appPolicy then
			local v = {
				name = AppPage.SdkShare,
				extraProps = {
					universeId = universeId,
					context = "GameDetailsMoreWebURL",
				},
			}
			if FFlagSignalsNavP3Dispatch then
				navigationCommands.down(navigationCommands.fromLegacyPage(v))
			else
				dispatch(NavigateDown(v))
			end
		else
			fetchShareLinkId(universeId)
				:andThen(function(linkId)
					local url, stamp = generateExperienceDetailsShareLinkUrl(linkId, universeId, placeId)

					gameShareExperienceLink({
						ctx = ctx,
						uid = tostring(Players.LocalPlayer and Players.LocalPlayer.UserId),
						placeId = placeId,
						shortShareLinkFailed = not linkId,
						shareToAppsflyer = true,
						stamp = stamp,
						linkId = linkId,
						targetId = if FFlagLuaAppAddUniverseIdToEngagementEvents then universeId else nil,
					}, ctx)

					default:shareUrl({
						url = url,
						context = "GameDetailsMoreWebURL",
					})
				end)
				:catch(
					function(_)
						local url, stamp = generateExperienceDetailsShareLinkUrl(nil, universeId, placeId) -- inferred equivalent call

						gameShareExperienceLink({
							ctx = ctx,
							uid = tostring(Players.LocalPlayer and Players.LocalPlayer.UserId),
							placeId = placeId,
							shortShareLinkFailed = true,
							shareToAppsflyer = true,
							stamp = stamp,
							linkId = nil,
							targetId = if FFlagLuaAppAddUniverseIdToEngagementEvents then universeId else nil,
						}, ctx)

						default:shareUrl({
							url = url,
							context = "GameDetailsMoreWebURL",
						})
					end
				)
		end
	end, { universeId, placeId, appPolicy, dispatch, ctx })
end

return useExperienceDetailsShare