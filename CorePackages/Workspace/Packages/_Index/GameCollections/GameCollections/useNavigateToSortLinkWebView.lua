local GameCollections = script:FindFirstAncestor("GameCollections")
local parent = GameCollections.Parent

local useNavigation = require(parent.Navigation).useNavigation
local React = require(parent.React)
local UrlBuilder = require(parent.UrlBuilder).UrlBuilder
local AppPage = require(parent.RobloxAppEnums).AppPage
local useAppPolicy = require(parent.UniversalAppPolicy).useAppPolicy
local useRoactService = require(parent.RobloxAppHooks).useRoactService
local AppEventIngestService = require(parent.RoactServiceTags).AppEventIngestService
local t = require(parent.t)
local mutedError = require(parent.Loggers).mutedError
local LinkingProtocol = require(parent.LinkingProtocol)
local DeepLinkSource = LinkingProtocol.Enums.DeepLinkSource
local default = LinkingProtocol.LinkingProtocol.default

local strictInterface = t.strictInterface({
	action = t.string,
	linkPath = t.string,
	webViewSupported = t.boolean,
	gameSetTypeId = t.optional(t.string),
	durationInSeconds = t.optional(t.number),
})

local function validateEventSchema(p) -- 1 equivalent call inferred from this helper
	local success, result = strictInterface(p)

	if not success then
		mutedError(result)
	end
end

local function useNavigateToSortLinkWebView()
	local navigation = useNavigation()
	local webViewSupported = useAppPolicy(function(p)
		return p.getWebViewSupport()
	end)
	local roactService = useRoactService(AppEventIngestService)

	return React.useCallback(
		function(linkPath: string, p: string, title: string, gameSetTypeId: string?, callback)
			local function fn(action: string, durationInSeconds: number?) -- 3 equivalent calls inferred from this helper
				local v = {
					linkPath = linkPath,
					action = action,
					gameSetTypeId = gameSetTypeId,
					webViewSupported = webViewSupported,
					durationInSeconds = durationInSeconds,
				}
				validateEventSchema(v) -- inferred equivalent call

				roactService:sendEventDeferred(p, "navigateToSortLink", v)
			end
			fn("click") -- inferred equivalent call

			if webViewSupported then
				local detail = UrlBuilder.fromString(
					if string.find(linkPath, "/") == 1 then linkPath:gsub("/", "www:", 1) else linkPath
				)()
				local startTime = os.clock()
				fn("open") -- inferred equivalent call

				default:isURLRegistered(detail):andThen(function(flag)
					if flag then
						if default:isInternalDlicEnabled() then
							local internalDlic = default:createInternalDlic(detail, DeepLinkSource.LuaInternal)
							default:detectDeeplinkIntent(internalDlic)
						else
							default:detectURL(detail)
						end
					else
						navigation.navigate(AppPage.GenericWebPage, {
							detail = detail,
							extraProps = {
								title = title,
								onClose = function()
									local now = os.clock()
									local elapsed = now - startTime
									fn("close", elapsed) -- inferred equivalent call

									if callback then
										callback()
									end
								end,
							},
						})
					end
				end)
			else
				warn("WebView is not supported on this platform")
			end
		end,
		{ navigation, webViewSupported }
	)
end

return useNavigateToSortLinkWebView