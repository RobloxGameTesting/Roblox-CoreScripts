local InterstitialAdPlayer = script:FindFirstAncestor("InterstitialAdPlayer")
local parent = InterstitialAdPlayer.Parent

local VideoPlayer = require(parent.VideoPlayer)
local Foundation = require(parent.Foundation)
local Http = require(parent.Http)
local React = require(parent.React)
local UniversalAppPolicy = require(parent.UniversalAppPolicy)

local AbuseReport = require(InterstitialAdPlayer.AbuseReport)
local FFlagLuaAppInterstitialAdEndCard = require(InterstitialAdPlayer.Flags.FFlagLuaAppInterstitialAdEndCard)
local FFlagLuaAppInterstitialAdPlayerEvents = require(InterstitialAdPlayer.Flags.FFlagLuaAppInterstitialAdPlayerEvents)
local InterstitialAdPlayerTelemetry = require(InterstitialAdPlayer.InterstitialAdPlayerTelemetry)
local MeasurementTelemetry = require(InterstitialAdPlayer.MeasurementTelemetry)
local PlusUpsell = require(InterstitialAdPlayer.PlusUpsell)
local types = require(InterstitialAdPlayer.types)

local Environment = {}

local learnMoreUrl = game:DefineFastString("LuaAppInterstitialAdLearnMoreUrl", "")

local FFlagLuaAppInterstitialAdEndCardImage = require(InterstitialAdPlayer.Flags.FFlagLuaAppInterstitialAdEndCardImage)
local FFlagLuaAppInterstitialAdPlayerR1 = require(InterstitialAdPlayer.Flags.FFlagLuaAppInterstitialAdPlayerR1)
local FFlagLuaAppInterstitialAdPlusUpsell = require(InterstitialAdPlayer.Flags.FFlagLuaAppInterstitialAdPlusUpsell)
local FFlagLuaAppInterstitialAdPlusUpsellSheet = require(InterstitialAdPlayer.Flags.FFlagLuaAppInterstitialAdPlusUpsellSheet)

local text = Http.Url.APIS_URL .. "abuse-reporting/v1/abuse-report"
local v = {
	eventName = "InterstitialAdReportSentCounter",
	backends = { "RobloxTelemetryCounter" },
	lastUpdated = { 26, 11, 17 },
	description = "\t\tCounts the interstitial ad's abuse reports the user submitted, so InterstitialAdReportFailedCounter gives a rate.\n\t",
}

local v2 = {
	eventName = "InterstitialAdReportFailedCounter",
	backends = { "RobloxTelemetryCounter" },
	lastUpdated = { 26, 11, 19 },
	description = [[
		Counts the interstitial ad's abuse reports that could not be filed.
		Custom field "stage" is where it failed: user (not signed in), encode or http.
	]],
}

local v3 = if FFlagLuaAppInterstitialAdEndCardImage
	then {
		eventName = "InterstitialAdEndCardImageCounter",
		backends = { "RobloxTelemetryCounter" },
		lastUpdated = { 26, 12, 7 },
		description = [[
			Counts the interstitial ad's end card images, the advertiser's own: shown, then how they loaded.
			Custom field "outcome": shown (the end card shows one), loaded, or failed (it failed or timed out, and the
			end card dims the last frame). shown less loaded and failed is the users who left before it settled.
		]],
	}
	else nil

local v4 = {
	eventName = "InterstitialAdPlusUpsellCounter",
	backends = { "RobloxTelemetryCounter" },
	lastUpdated = { 26, 12, 4 },
	description = [[
		Counts what the interstitial ad's Plus upsell did, so each place it is offered gets its own rates.
		Custom field "action": shown (the chip, once per ad), tapped or subscribed.
		Custom field "source": where it was offered: chip, menu (the player's) or end_card (the end card's menu).
	]],
}

local v5 = {
	eventName = "InterstitialAdPlusUpsellUnexpectedCounter",
	backends = { "RobloxTelemetryCounter" },
	lastUpdated = { 26, 12, 2 },
	description = [[
		Counts what the interstitial ad's Plus upsell did that the player doesn't expect.
		Custom field "outcome": open_failed (the upsell couldn't open) or the flow's complete reason when it isn't one the
		player handles (UpsellPurchaseFailed, which skipping the purchase result rules out, or a new reason).
	]],
}

local v6 = if FFlagLuaAppInterstitialAdPlusUpsellSheet
	then {
		title = "Subscribe to Plus",
		showTitleIcon = false,
		description = "Subscribe to Plus to explore benefits like no pre-roll ads, and more.",
		leadingBenefits = {
			{
				iconName = Foundation.Enums.IconName.CirclePlay,
				text = "No pre-roll ads. You may see other ads on home or in-game.",
			},
		},
		showRobuxTransferBenefit = false,
		showPriceOnCta = true,
		compactLayout = true,
		sheetSize = Foundation.Enums.DialogSize.Large,
	}
	else nil

function Environment.plusUpsellSheetOptions(fFlagRobloxPlusSheetLayoutOptions: boolean)
	return if fFlagRobloxPlusSheetLayoutOptions then v6 else nil
end

local function readAppPolicy(MemStorageService, HttpService, p: number)
	local success, result = pcall(function()
		return MemStorageService:GetItem(`GUAC:{p}:app-policy`)
	end)
	if not success or result == nil or result == "" then
		return nil
	end
	local success2, result2 = pcall(HttpService.JSONDecode, HttpService, result)
	return if success2 and typeof(result2) == "table" then result2 else nil
end

local function plusUpsellDeps(HttpService, TelemetryService)
	local internalWrapper = Http.NetworkLayers.requestInternalWrapper(HttpService)
	return {
		request = function(p: string)
			local success, result = internalWrapper(Http.Url.APIS_URL .. p, "GET"):await()
			return if success then result else nil
		end,
		openUpsell = function(p: number, callback)
			local RobloxSubscriptionPurchaseApp = require(parent.RobloxSubscriptionPurchaseApp)
			local robloxSubscriptionFlowCompleteReason = RobloxSubscriptionPurchaseApp.RobloxSubscriptionFlowCompleteReason
			local dict = {
				[robloxSubscriptionFlowCompleteReason.UpsellPurchaseSucceeded] = "Succeeded",
				[robloxSubscriptionFlowCompleteReason.UpsellDismissed] = "Dismissed",
				[robloxSubscriptionFlowCompleteReason.UpsellPurchaseAttempted] = "Attempted",
			}

			local plusUpsellSheetOptions
			if FFlagLuaAppInterstitialAdPlusUpsellSheet then
				plusUpsellSheetOptions = Environment.plusUpsellSheetOptions(
					RobloxSubscriptionPurchaseApp.Flags.FFlagRobloxPlusSheetLayoutOptions
				)
			end

			return RobloxSubscriptionPurchaseApp.initiateRobloxSubscriptionPurchase(
				plusUpsellSheetOptions,
				{
					onFlowComplete = function(key)
						callback(dict[key] or tostring(key))
					end,
				},
				p,
				if plusUpsellSheetOptions then RobloxSubscriptionPurchaseApp.SurfaceName.InterstitialAd else RobloxSubscriptionPurchaseApp.SurfaceName.Unspecified,
				RobloxSubscriptionPurchaseApp.SurfaceContext.InGame,
				{ skipWaitingForPurchaseResult = true }
			)
		end,
		wait = function(duration: number)
			task.wait(duration)
		end,
		spawn = function(callback)
			task.spawn(callback)
		end,

		count = function(action, source)
			pcall(function()
				TelemetryService:LogCounter(
					v4,
					{ customFields = { action = action, source = source } },
					1
				)
			end)
		end,
		countUnexpected = function(outcome: string)
			pcall(function()
				TelemetryService:LogCounter(v5, { customFields = { outcome = outcome } }, 1)
			end)
		end,
	}
end

local function nowMs()
	return DateTime.now().UnixTimestampMillis
end

function Environment.default()
	local BrowserService = game:GetService("BrowserService")
	local ContentProvider = game:GetService("ContentProvider")
	local GuiService = game:GetService("GuiService")
	local HttpService = game:GetService("HttpService")
	local LinkingService = game:GetService("LinkingService")
	local MemStorageService = game:GetService("MemStorageService")
	local RunService = game:GetService("RunService")
	local TelemetryService = game:GetService("TelemetryService")
	local UserInputService = game:GetService("UserInputService")
	local WebViewService = game:GetService("WebViewService")
	local internalWrapper = Http.NetworkLayers.requestInternalWrapper(HttpService)
	local webViewService = game:GetEngineFeature("WebViewService")

	local v7 = if FFlagLuaAppInterstitialAdPlusUpsell then plusUpsellDeps(HttpService, TelemetryService) else nil

	return {
		heartbeat = RunService.Heartbeat,
		inputBegan = UserInputService.InputBegan,
		isTypingText = function(): boolean
			return UserInputService:GetFocusedTextBox() ~= nil
		end,
		leaveRequested = GuiService.ShowLeaveConfirmation,

		openBrowser = function(url: string, callback)
			return pcall(function()
				if webViewService then
					local onWindowClosedConnection
					onWindowClosedConnection = WebViewService.OnWindowClosed:Connect(function()
						onWindowClosedConnection:Disconnect()
						WebViewService:CloseWindow()
						callback()
					end)
					WebViewService:OpenWindow(url, nil, true, nil, nil, true)
					return
				end
				local browserWindowClosedConnection
				browserWindowClosedConnection = BrowserService.BrowserWindowClosed:Connect(function()
					browserWindowClosedConnection:Disconnect()
					callback()
				end)
				BrowserService:SendCommand(HttpService:JSONEncode({
					command = "open",
					url = url,
					visible = true,
					isGenericWebview = true,
					showDomainAsTitle = true,
				}))
			end)
		end,
		closeBrowser = function()
			pcall(function()
				if webViewService then
					WebViewService:CloseWindow()
				else
					BrowserService:CloseBrowserWindow()
				end
			end)
		end,
		openExternally = function(p: string)
			task.spawn(function()
				pcall(LinkingService.OpenUrl, LinkingService, p)
			end)
		end,
		learnMoreUrl = learnMoreUrl,
		preloadFonts = function(contentIds)
			ContentProvider:PreloadAsync(contentIds)
		end,
		preloadImage = if FFlagLuaAppInterstitialAdPlayerR1 or FFlagLuaAppInterstitialAdEndCardImage
			then function(p: string)
				task.spawn(function()
					pcall(function()
						ContentProvider:PreloadAsync({ p })
					end)
				end)
			end
			else nil,

		countEndCardImage = if FFlagLuaAppInterstitialAdEndCardImage
			then function(outcome)
				pcall(function()
					TelemetryService:LogCounter(
						v3,
						{ customFields = { outcome = outcome } },
						1
					)
				end)
			end
			else nil,

		reportAd = function(url, p: number, p2: string, p3: string): boolean
			TelemetryService:LogCounter(v, {}, 1)
			local function failed(stage: string)
				TelemetryService:LogCounter(v2, { customFields = { stage = stage } }, 1)
			end
			if p <= 0 then
				failed("user")
				return false
			end

			local success, result = pcall(HttpService.JSONEncode, HttpService, AbuseReport.request(url, p, p2, p3))
			if success then
				internalWrapper(text, "POST", { postBody = result }):catch(function()
					failed("http")
				end)
				return true
			end

			failed("encode")
			return false
		end,

		illegalContentReportingUrl = function(p: string, p2: number): string?
			local appPolicy = readAppPolicy(MemStorageService, HttpService, p2)
			if
				appPolicy ~= nil
				and not UniversalAppPolicy.AppFeaturePolicies(appPolicy).getShowIllegalContentReportingUI()
			then
				return nil
			end
			local text = `{Http.Url.CREATOR_HUB_URL}store/asset/{p}`
			return `{Http.Url.BASE_URL}illegal-content-reporting?contentURL={HttpService:UrlEncode(text)}`
		end,
		nowMs = nowMs,
		offersPlusUpsell = if FFlagLuaAppInterstitialAdPlusUpsell
			then function(p: number): boolean
				if p <= 0 then
					return false
				end

				local appPolicy = readAppPolicy(MemStorageService, HttpService, p)
				if
					appPolicy ~= nil
					and UniversalAppPolicy.AppFeaturePolicies(appPolicy).getDisableBlackbirdEntrypoints()
				then
					return false
				end

				return PlusUpsell.isSubscriber(v7) == false
			end
			else nil,

		openPlusUpsell = if FFlagLuaAppInterstitialAdPlusUpsell
			then function(p: number, p2, p3)
				return PlusUpsell.open(v7, p, p2, p3)
			end
			else nil,

		countPlusUpsell = if FFlagLuaAppInterstitialAdPlusUpsell then v7.count else nil,
		ensureLocalPlayer = if FFlagLuaAppInterstitialAdPlusUpsell
			then function(p: number)
				local Players = game:GetService("Players")
				if p <= 0 or Players.LocalPlayer ~= nil then
					return
				end

				pcall(function()
					local localPlayer = Players:CreateLocalPlayer()
					Players:SetLocalPlayerInfo(
						p,
						localPlayer.Name,
						localPlayer.DisplayName,
						localPlayer.MembershipType,
						localPlayer:GetUnder13()
					)
				end)
			end
			else nil,

		gameName = if FFlagLuaAppInterstitialAdEndCard
			then function(p: number)
				local success, result = pcall(function()
					return game:GetService("MarketplaceService"):GetProductInfoAsync(p)
				end)
				if success and result and typeof(result.Name) == "string" and result.Name ~= "" then
					return result.Name
				end
				return nil
			end
			else nil,

		sink = MeasurementTelemetry.createSink(TelemetryService, nowMs),
		interstitialAdPlayerTelemetry =
			if FFlagLuaAppInterstitialAdPlayerEvents then InterstitialAdPlayerTelemetry else nil,

		VideoDisplay = VideoPlayer.VideoDisplay,
	}
end

return Environment