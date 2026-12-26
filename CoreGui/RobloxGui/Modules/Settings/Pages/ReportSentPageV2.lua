local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local CorePackages = game:GetService("CorePackages")

local RobloxGui = CoreGui:WaitForChild("RobloxGui")
local Modules = RobloxGui:WaitForChild("Modules")

local RbxAnalyticsService = game:GetService("RbxAnalyticsService")
local EventIngestService = game:GetService("EventIngestService")
local analytics = require(CorePackages.Workspace.Packages.Analytics).Analytics.new(RbxAnalyticsService)
local eventIngest = require(CorePackages.Workspace.Packages.Analytics).AnalyticsReporters.EventIngest
local Roact = require(CorePackages.Packages.Roact)
local Settings = script:FindFirstAncestor("Settings")
local SettingsPageFactory = require(Modules.Settings.SettingsPageFactory)
local Create = require(CorePackages.Workspace.Packages.AppCommonLib).Create
local ReportAbuseAnalytics = require(RobloxGui.Modules.AbuseReportMenu).ReportAbuseAnalytics
local BlockingAnalytics = require(Settings.Analytics.BlockingAnalytics)
local CoreScriptsRootProvider = require(CorePackages.Workspace.Packages.CoreScriptsRoactCommon).CoreScriptsRootProvider
local FocusNavigationUtils = require(CorePackages.Workspace.Packages.FocusNavigationUtils)
local FocusRoot = FocusNavigationUtils.FocusRoot
local FocusNavigableSurfaceIdentifierEnum = FocusNavigationUtils.FocusNavigableSurfaceIdentifierEnum

local ReportConfirmationContainer = require(Settings.Components.ReportConfirmation.ReportConfirmationContainer)

local Chrome = RobloxGui.Modules.Chrome
local enabled = require(CorePackages.Workspace.Packages.Chrome).Enabled()
local Service = if enabled then require(Chrome.Service) else nil
local SharedFlags = require(CorePackages.Workspace.Packages.SharedFlags)
local FFlagEnableConsoleExpControls = SharedFlags.FFlagEnableConsoleExpControls

local tree
local function fn() -- 2 equivalent calls inferred from this helper
	if tree ~= nil then
		Roact.unmount(tree)
		tree = nil
	end
end

local localPlayer = Players.LocalPlayer
while not localPlayer do
	Players.ChildAdded:wait()
	localPlayer = Players.LocalPlayer
end

local reportAbuseAnalytics = ReportAbuseAnalytics.new(
	eventIngest.new(EventIngestService),
	analytics.Diag,
	ReportAbuseAnalytics.MenuContexts.LegacySentPage
)

local blockingAnalytics = BlockingAnalytics.new(localPlayer.UserId, { EventStream = RbxAnalyticsService })

local function Initialize()
	local newPage = SettingsPageFactory:CreateNewPage()

	newPage.TabHeader = nil
	newPage.PageListLayout.Parent = nil
	newPage.ShouldShowBottomBar = false
	newPage.ShouldShowHubBar = false
	newPage.IsPageClipped = false
	newPage.Page.Name = "ReportSentPageV2"
	newPage.Page.Size = UDim2.fromScale(1, 0)
	newPage.Page.AutomaticSize = Enum.AutomaticSize.Y

	newPage.Root = Create("Frame")({
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		Name = "ReportSentContents",
		Parent = newPage.Page,
	})

	return newPage
end

local ReportSentPageV2 = Initialize()

function ReportSentPageV2:UpdateMenu()
	local reportedPlayer = self.ReportedPlayer
	fn() -- inferred equivalent call

	if self.settingsShowChangedSignal then
		self.settingsShowChangedSignal:disconnect()
		self.settingsShowChangedSignal = nil
	end

	self.settingsShowChangedSignal = self.HubRef.SettingsShowSignal:connect(function(flag)
		if not flag then
			self:HandleDone()
		end
	end)

	local bindableEvent = Instance.new("BindableEvent")
	local absoluteSize = self.Root:GetPropertyChangedSignal("AbsoluteSize")
	self.SizeChangedSignal = absoluteSize:Connect(function()
		bindableEvent:Fire(self.Root.AbsoluteSize)
	end)

	local props = {
		player = {
			UserId = reportedPlayer.UserId,
			Name = reportedPlayer.Name,
			DisplayName = reportedPlayer.DisplayName,
		},
		closeMenu = function()
			self:HandleDone()
		end,
		isVoiceReport = self.isVoiceReport,
		ZIndex = self.HubRef.Shield.ZIndex + 1,
		reportAbuseAnalytics = reportAbuseAnalytics,
		blockingAnalytics = blockingAnalytics,
		onSizeChanged = bindableEvent.Event,
	}

	local element = Roact.createElement(CoreScriptsRootProvider, {}, {
		FocusRoot = Roact.createElement(FocusRoot, {
			surfaceIdentifier = FocusNavigableSurfaceIdentifierEnum.RouterView,
			isIsolated = true,
			isAutoFocusRoot = true,
		}, {
			ThankYouScreenRoot = Roact.createElement(ReportConfirmationContainer, props),
		}),
	})

	if enabled and FFlagEnableConsoleExpControls then
		Service:setHideShortcutBar("ReportSentPageV2", true)
	end

	tree = Roact.mount(element, self.Root, "ReportSentPageV2")
end

function ReportSentPageV2:ShowReportedPlayer(reportedPlayer, isVoiceReport)
	self.ReportedPlayer = reportedPlayer
	self.isVoiceReport = isVoiceReport
	self:UpdateMenu()

	self.HubRef:SwitchToPage(ReportSentPageV2, true)
end

function ReportSentPageV2:HandleDone()
	if enabled and FFlagEnableConsoleExpControls then
		Service:setHideShortcutBar("ReportSentPageV2", false)
	end
	fn() -- inferred equivalent call

	if self.settingsShowChangedSignal then
		self.settingsShowChangedSignal:disconnect()
		self.settingsShowChangedSignal = nil
	end

	if self.SizeChangedSignal then
		self.SizeChangedSignal:disconnect()
		self.SizeChangedSignal = nil
	end

	self.HubRef:SetVisibility(false, true)
end

return ReportSentPageV2