local AuthCommon = script:FindFirstAncestor("AuthCommon")
local parent = AuthCommon.Parent

local GetFFlagEnableUnifiedWebViews = require(parent.SharedFlags).GetFFlagEnableUnifiedWebViews

local HttpService = game:GetService("HttpService")
local BrowserService = game:GetService("BrowserService")
local WebViewService = if GetFFlagEnableUnifiedWebViews() then game:GetService("WebViewService") else nil

local navigateSideways = require(parent.NavigationRodux).Thunks.NavigateSideways
local FFlagSignalsNavP3Dispatch = require(parent.SharedFlags).FFlagSignalsNavP3Dispatch

local navigationCommands =
	if FFlagSignalsNavP3Dispatch then require(parent.RobloxAppNavigation).NavigationCommands else nil

local HandleAuthTicket = require(AuthCommon.Thunks.HandleAuthTicket)
local launchContext = require(parent.AppStartup).Enums.LaunchContext
local AppPage = require(parent.RobloxAppEnums).AppPage

local defineFastFlag = game:DefineFastFlag("EnableJoinV2PreAuthDeepLink", false)
local defineFastFlag2 = game:DefineFastFlag("EnableAccountRecoveryPreAuthDeepLink2", true)

local defineFastInt = game:DefineFastInt("WaitAfterCloseChallengeWebViewSeconds", 500)

local PreAuthDeepLinkMap = {
	{
		regexPattern = "roblox.*//testing/preauth.*",
		handler = function(a, b): boolean
			print("preauth deeplink example called with query params:")
			for k, value in pairs(a) do
				print(k, "=", value)
			end

			print("context:")
			for k, v in pairs(b) do
				print(k, "=", v)
			end

			return true
		end,
		preauthOnly = false,
	},
}

if defineFastFlag then
	table.insert(PreAuthDeepLinkMap, {
		regexPattern = "roblox.*://join_v2/join.*",
		handler = function(request, data)
			local function fn()
				return data.dispatch(
					data.launchApp(
						data.networking,
						data.omniRecommendationsRequest,
						data.analytics,
						data.appPolicy,
						launchContext.Login
					)
				)
			end

			local function fn2()
				return data.dispatch(data.resetAppState())
			end

			return HandleAuthTicket(
				data.networking,
				request.ticket,
				request.placelauncherurl,
				fn,
				fn2
			)
		end,
		preauthOnly = false,
	})
end

if defineFastFlag2 then
	table.insert(PreAuthDeepLinkMap, {
		regexPattern = "roblox.*://navigation/account_recovery.*",
		handler = function(data, p)
			local origin = data.origin
			local extraProps = {}
			if origin == "login2SV" then
				extraProps = {
					continuingRecovery = false,
					recover2sv = true,
					recoverPassword = false,
					identifier = data.username,
				}
			elseif origin == "passwordReset2SV" then
				extraProps = {
					continuingRecovery = true,
					recover2sv = true,
					recoverPassword = true,
					recoverySessionID = data.recoverysessionid,
					identifier = data.username,
				}
			end

			if GetFFlagEnableUnifiedWebViews() then
				WebViewService:CloseWindow()
			else
				BrowserService:CloseBrowserWindow()
			end

			if origin == "login2SV" then
				task.wait(defineFastInt / 1000)
			end

			local v = {
				name = AppPage.AccountRecovery,
				detail = HttpService:GenerateGUID(false):lower(),
				extraProps = extraProps,
			}
			if FFlagSignalsNavP3Dispatch then
				return navigationCommands.sideways(navigationCommands.fromLegacyPage(v))
			end
			return p.dispatch(navigateSideways(v))
		end,
		preauthOnly = false,
	})
end

return PreAuthDeepLinkMap