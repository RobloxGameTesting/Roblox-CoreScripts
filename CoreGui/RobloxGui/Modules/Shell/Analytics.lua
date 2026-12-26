local CoreGui = game:GetService("CoreGui")
local RobloxGui = CoreGui:FindFirstChild("RobloxGui")
local CorePackages = game:GetService("CorePackages")
local Modules = RobloxGui:FindFirstChild("Modules")
local Shell = Modules:FindFirstChild("Shell")

local eventStream = require(CorePackages.Workspace.Packages.Analytics).AnalyticsReporters.EventStream

local userInteractions = require(CorePackages.Workspace.Packages.Analytics).Events.userInteractions
local pageHeartbeat = require(CorePackages.Workspace.Packages.Analytics).Events.pageHeartbeat
local contentHistory = require(Shell.XboxPrimaryNav:FindFirstChild("contentHistory"))
local XboxPrimaryNavIXPTest = require(Shell.Experiment.XboxPrimaryNavIXPTest)
local GetFIntXboxPrimaryNavABLogging = require(Shell.Flags.GetFIntXboxPrimaryNavABLogging)

local RbxAnalyticsService
pcall(function() RbxAnalyticsService = game:GetService("RbxAnalyticsService") end)
local EventIngestService = game:GetService("EventIngestService")
local UserInputService = game:GetService("UserInputService")

local object = eventStream.new(RbxAnalyticsService)

local Analytics = {}

local config = {
	TenFoot = "tenFoot",
	Classic = "classic",
}

local function getNavigationVersion(): string
	if XboxPrimaryNavIXPTest.isUserEnrolled() then
		return "tenFoot"
	end

	return "classic"
end

local function setRBXEvent(value: string?, options) -- 1 equivalent call inferred from this helper
	local text, text2
	local success = pcall(function()
		if UserInputService:GetPlatform() == Enum.Platform.XBoxOne then
			text = "console"
			text2 = "XboxOne"
			value = value or ""
			options = options or {}
			EventIngestService:SetRBXEvent(text, text2, value, options)
		end
	end)

	return success
end

local function setRBXEventStream(value: string?, options) -- 1 equivalent call inferred from this helper
	local text, text2
	local success = pcall(function()
		if UserInputService:GetPlatform() == Enum.Platform.XBoxOne then
			text = "console"
			text2 = "XboxOne"
			value = value or ""
			options = options or {}
			EventIngestService:SetRBXEventStream(text, text2, value, options)
		end
	end)

	return success
end

local function releaseRBXEventStream(_)
	local text
	local success = pcall(function()
		if UserInputService:GetPlatform() == Enum.Platform.XBoxOne then
			text = "console"
			RbxAnalyticsService:ReleaseRBXEventStream(text)
		end
	end)

	return success
end

local function updateHeartbeatObject(p) -- 1 equivalent call inferred from this helper
	local success = pcall(function()
		RbxAnalyticsService:UpdateHeartbeatObject(p)
	end)

	return success
end

local function reportCounter(value: string?, value2: number?) -- 1 equivalent call inferred from this helper
	local success = pcall(function()
		if UserInputService:GetPlatform() == Enum.Platform.XBoxOne then
			value = value or ""
			value = "Xbox-" .. tostring(value)
			value2 = value2 or 1
			RbxAnalyticsService:ReportCounter(value, value2)
		end
	end)

	return success
end

function Analytics.SetRBXEvent(value, options)
	setRBXEvent(value, options) -- inferred equivalent call
end

function Analytics.SetRBXEventStream(value, options)
	setRBXEventStream(value, options) -- inferred equivalent call
end

function Analytics.UpdateHeartbeatObject(p)
	updateHeartbeatObject(p) -- inferred equivalent call
end

function Analytics.ReportCounter(value, value2)
	reportCounter(value, value2) -- inferred equivalent call
end

function Analytics.reportPageChanged()
	userInteractions(object, "luaPage")
end

function Analytics.reportPageHeartbeat(a, b)
	pageHeartbeat(object, a, b)
end

function Analytics.reportNavigation(activationType, toContent, contentType)
	local lastContentName = contentHistory:getLastContentName()

	if toContent ~= lastContentName then
		local v = "Navigation"

		local v2 = {
			activationType = activationType,
			toContent = toContent,
			fromContent = lastContentName,
			contentType = contentType,
			navigationVersion = if XboxPrimaryNavIXPTest.isUserEnrolled() then config.TenFoot else config.Classic,
		}

		local text, text2
		pcall(function()
			if UserInputService:GetPlatform() == Enum.Platform.XBoxOne then
				text = "console"
				text2 = "XboxOne"
				v = v or ""
				v2 = v2 or {}
				EventIngestService:SetRBXEventStream(text, text2, v, v2)
			end
		end)

		if GetFIntXboxPrimaryNavABLogging() > 1 then
			print(
				"[ANALYTICS] Navigation",
				"ActivationType:",
				activationType,
				"| ContentName:",
				toContent,
				"| ContentType:",
				contentType,
				"| PrevContentName:",
				lastContentName,
				"| NavigationVersion:",
				if XboxPrimaryNavIXPTest.isUserEnrolled() then config.TenFoot else config.Classic
			)
		end
	end
end

local function reportNavigationLoaded(toContent)
	local lastContentName = contentHistory:getLastContentName()

	if toContent ~= lastContentName then
		local v = "NavigationLoaded"
		local v2 = {
			toContent = toContent,
			fromContent = lastContentName,
			navigationVersion = if XboxPrimaryNavIXPTest.isUserEnrolled() then config.TenFoot else config.Classic,
		}
		local text, text2
		pcall(function()
			if UserInputService:GetPlatform() == Enum.Platform.XBoxOne then
				text = "console"
				text2 = "XboxOne"
				v = v or ""
				v2 = v2 or {}
				EventIngestService:SetRBXEventStream(text, text2, v, v2)
			end
		end)

		if GetFIntXboxPrimaryNavABLogging() > 1 then
			print(
				"[ANALYTICS] NavigationLoaded ContentName:",
				toContent,
				"| PrevContentName:",
				lastContentName,
				"| NavigationVersion:",
				if XboxPrimaryNavIXPTest.isUserEnrolled() then config.TenFoot else config.Classic
			)
		end
	end
end

function Analytics.reportNavigationLoaded(toContent)
	if XboxPrimaryNavIXPTest.isUserEnrolled() then
		reportNavigationLoaded(toContent)
	else
		spawn(function() reportNavigationLoaded(toContent) end)
	end
end

function Analytics.reportBackNavigation(fromContent)
	local lastContentName = contentHistory:getLastContentName()

	local v = "NavigationBack"
	local v2 = {
		fromContent = fromContent,
		toContent = lastContentName,
		navigationVersion = if XboxPrimaryNavIXPTest.isUserEnrolled() then config.TenFoot else config.Classic,
	}
	local text, text2
	pcall(function()
		if UserInputService:GetPlatform() == Enum.Platform.XBoxOne then
			text = "console"
			text2 = "XboxOne"
			v = v or ""
			v2 = v2 or {}
			EventIngestService:SetRBXEventStream(text, text2, v, v2)
		end
	end)

	if GetFIntXboxPrimaryNavABLogging() > 1 then
		print(
			"[ANALYTICS] NavigationBack FromContent:",
			fromContent,
			"| ToContent:",
			lastContentName,
			"| NavigationVersion:",
			if XboxPrimaryNavIXPTest.isUserEnrolled() then config.TenFoot else config.Classic
		)
	end
end

local dict = {
	WidgetId = "WidgetName",
	AppHubId = "AppHub",
	AvatarEditorScreenId = "AvatarEditorScreen",
	AvatarPaneId = "AvatarPane",
	AvatarTileId = "AvatarTile",
	BadgeOverlayId = "BadgeOverlay",
	BaseCarouselScreenId = "BaseCarouselScreen",
	BaseOverlayId = "BaseOverlay",
	BaseTileId = "BaseTile",
	ConfirmPromptId = "ConfirmPrompt",
	DisableCrossplayOverlayId = "DisableCrossplayOverlay",
	EnableCrossplayOverlayId = "EnableCrossplayOverlay",
	EngagementScreenId = "EngagementScreen",
	ErrorOverlayId = "ErrorOverlay",
	GameDetailId = "GameDetail",
	GameGenreScreenId = "GameGenreScreen",
	GamesPaneId = "GamesPane",
	GameSearchScreenId = "GameSearchScreen",
	HomePaneId = "HomePane",
	ImageOverlayId = "ImageOverlay",
	LinkAccountScreenId = "LinkAccountScreen",
	NoActionOverlayId = "NoActionOverlay",
	OutfitTileId = "OutfitTile",
	OverscanScreenId = "OverscanScreen",
	PurchasePackagePromptId = "PurchasePackagePrompt",
	ReportOverlayId = "ReportOverlay",
	RobuxBalanceOverlayId = "RobuxBalanceOverlay",
	SetAccountCredentialsScreenId = "SetAccountCredentialsScreen",
	SettingsScreenId = "SettingsScreen",
	SideBarId = "SideBar",
	SignInScreenId = "SignInScreen",
	SocialPaneId = "SocialPane",
	StorePaneId = "StorePane",
	TabDockId = "TabDock",
	UnlinkAccountOverlayId = "UnlinkAccountOverlay",
	UnlinkAccountScreenId = "UnlinkAccountScreen",
	TwoFactorScreen = "TwoFactorScreen",
	CrossDeviceLoginScreen = "CrossDeviceLoginScreen",
	StoreScreenId = "StoreScreen",
	SearchScreenId = "SearchScreen",
	PartyUiId = "PartyUi",
}

local dict2 = {
	HomeId = "HomeTab",
	AvatarId = "AvatarTab",
	DiscoverId = "DiscoverTab",
	FriendsId = "FriendsTab",
	StoreId = "StoreTab",
	SearchId = "SearchTab",
	SettingsId = "SettingsTab",
}

function Analytics.WidgetNames(key)
	return dict and dict[key] or key
end

function Analytics.TabNames(key)
	return dict2 and dict2[key] or key
end

return Analytics