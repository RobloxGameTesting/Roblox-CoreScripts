local CoreGui = game:GetService("CoreGui")
local Players = game:GetService("Players")
local RbxAnalyticsService = game:GetService("RbxAnalyticsService")
local CorePackages = game:GetService("CorePackages")

local RobloxGui = CoreGui:WaitForChild("RobloxGui")
local Modules = RobloxGui:WaitForChild("Modules")

local BlockingUtility = require(CorePackages.Workspace.Packages.BlockingUtility)
local SettingsPageFactory = require(Modules.Settings.SettingsPageFactory)
local RobloxTranslator = require(CorePackages.Workspace.Packages.RobloxTranslator)
local onBlockButtonActivated = require(script:FindFirstAncestor("Settings").onBlockButtonActivated)
local BlockingAnalytics = require(script:FindFirstAncestor("Settings").Analytics.BlockingAnalytics)
local Utility = require(Modules.Settings.Utility)
local Theme = require(Modules.Settings.Theme)
local Create = require(CorePackages.Workspace.Packages.AppCommonLib).Create

local localPlayer = Players.LocalPlayer
while not localPlayer do
	Players.ChildAdded:wait()
	localPlayer = Players.LocalPlayer
end

local blockingAnalytics = BlockingAnalytics.new(localPlayer.UserId, { EventStream = RbxAnalyticsService })

local textSize = Theme.textSize(36)
local textSize2 = Theme.textSize(24)
local textSize3 = Theme.textSize(16)

local function Initialize()
	local newPage = SettingsPageFactory:CreateNewPage()

	newPage.TabHeader = nil
	newPage.PageListLayout.Parent = nil
	newPage.ShouldShowBottomBar = false
	newPage.ShouldShowHubBar = false
	newPage.IsPageClipped = false
	newPage.Page.Name = "ReportSentPage"
	newPage.Page.Size = UDim2.fromScale(1, 0)
	newPage.Page.AutomaticSize = Enum.AutomaticSize.Y

	newPage.Root = Create("Frame")({
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		Name = "ReportSentContents",
		Parent = newPage.Page,
	})

	newPage.RootLayout = Create("UIListLayout")({
		Name = "RootLayout",
		FillDirection = Enum.FillDirection.Vertical,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Parent = newPage.Root,
	})

	local function createTextLabel(name, text, textSize, layoutOrder)
		return Create("TextLabel")({
			Name = name,
			LayoutOrder = layoutOrder,
			Size = UDim2.fromScale(1, 0),
			BackgroundTransparency = 1,
			AutomaticSize = Enum.AutomaticSize.Y,
			Text = text,
			TextSize = textSize,
			Font = Theme.font(Enum.Font.SourceSansBold, "Bold"),
			TextWrap = true,
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextXAlignment = Enum.TextXAlignment.Center,
			Parent = newPage.Root,
		})
	end

	local function createButton(p, p2, layoutOrder, fn) -- 2 equivalent calls inferred from this helper
		local styledButton, v = Utility:MakeStyledButton(p, p2, UDim2.new(1, 0, 0, 50), fn)

		styledButton.LayoutOrder = layoutOrder
		styledButton.Parent = newPage.Root
		return styledButton, v
	end

	local function createSpacer(yOffset, layoutOrder)
		return Create("Frame")({
			LayoutOrder = layoutOrder,
			Name = "Spacer" .. tostring(layoutOrder),
			Size = UDim2.fromOffset(0, yOffset),
			Parent = newPage.Root,
		})
	end

	local text = RobloxTranslator:FormatByKey("Feature.SettingsHub.Heading.Report.ThanksForReport")
	newPage.TitleLabel = createTextLabel("TitleLabel", text, textSize, 0)

	local robloxTranslatorText = RobloxTranslator:FormatByKey("Feature.SettingsHub.Label.Report.ReceivedReportBody")
	newPage.BodyLabel = createTextLabel("BodyLabel", robloxTranslatorText, textSize2, 1)

	newPage.TopSpacer = createSpacer(10, 2)

	local text2 = RobloxTranslator:FormatByKey("Feature.SettingsHub.Label.Report.OtherActionsHeader")
	newPage.ActionHeader = createTextLabel("ActionHeader", text2, textSize3, 3)
	newPage.ActionHeader.TextXAlignment = Enum.TextXAlignment.Left

	local formatted = RobloxTranslator:FormatByKey("Feature.SettingsHub.Action.Block")
	newPage.BlockButton, newPage.BlockLabel = createButton("BlockButton", formatted, 4, function() -- inferred equivalent call
		newPage:HandleBlock()
	end)

	newPage.MiddleSpacer = createSpacer(20, 6)

	newPage.DoneButton = createButton( -- inferred equivalent call
		"DoneButton",
		RobloxTranslator:FormatByKey("Feature.SettingsHub.Action.Report.Done"),
		7,
		function()
			newPage:HandleDone()
		end
	)

	return newPage
end

local ReportSentPage = Initialize()

function ReportSentPage:UpdateActions()
	if self.ReportedPlayer then
		self.TopSpacer.Visible = true
		self.ActionHeader.Visible = true

		local isPlayerBlockedByUserId = BlockingUtility:IsPlayerBlockedByUserId(self.ReportedPlayer.UserId)
		self.BlockButton.Visible = not isPlayerBlockedByUserId

		local displayName = self.ReportedPlayer.DisplayName
		local name = self.ReportedPlayer.Name
		local text = RobloxTranslator:FormatByKey("Feature.SettingsHub.Label.Report.BlockDisplayName", {
			DISPLAY_NAME = displayName,
			RBX_NAME = name,
		})
		self.BlockLabel.Text = text
	else
		self.TopSpacer.Visible = false
		self.ActionHeader.Visible = false
		self.BlockButton.Visible = false
	end
end

function ReportSentPage:ShowReportedPlayer(reportedPlayer)
	self.ReportedPlayer = reportedPlayer
	self:UpdateActions()

	self.HubRef:SwitchToPage(ReportSentPage, true)
end

function ReportSentPage:HandleBlock()
	if self.ReportedPlayer then
		onBlockButtonActivated(self.ReportedPlayer, blockingAnalytics)
	end
	self:HandleDone()
end

function ReportSentPage:HandleDone()
	self.HubRef:SetVisibility(false, true)
end

return ReportSentPage