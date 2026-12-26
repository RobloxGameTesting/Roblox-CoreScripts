local CoreGui = game:GetService("CoreGui")
local CorePackages = game:GetService("CorePackages")
local RobloxGui = CoreGui:WaitForChild("RobloxGui")

local Roact = require(CorePackages.Packages.Roact)
local Utility = require(RobloxGui.Modules.Settings.Utility)
local BuilderIcons = require(CorePackages.Packages.BuilderIcons)
local uiblox = BuilderIcons.Migration.uiblox
local Foundation = require(CorePackages.Packages.Foundation)
local IconName = Foundation.Enums.IconName
local IconVariant = Foundation.Enums.IconVariant

local LegacyAbuseReportMenu = require(RobloxGui.Modules.AbuseReportMenu).LegacyAbuseReportMenu
local AbuseReportMenuV2 = require(RobloxGui.Modules.AbuseReportMenu).AbuseReportMenuV2
local ReportAbuseAnalytics = require(RobloxGui.Modules.AbuseReportMenu).ReportAbuseAnalytics

local Chrome = RobloxGui.Modules.Chrome
local enabled = require(CorePackages.Workspace.Packages.Chrome).Enabled()
local Service = if enabled then require(Chrome.Service) else nil

local SharedFlags = require(CorePackages.Workspace.Packages.SharedFlags)
local FFlagInExperienceReportClosingBugfix = SharedFlags.FFlagInExperienceReportClosingBugfix
local isSideSheetEnabled = require(CorePackages.Workspace.Packages.InExperienceSideSheetUtils.isSideSheetEnabled)

local FFlagHideShortcutsOnReportDropdown = require(RobloxGui.Modules.AbuseReportMenu.Flags.FFlagHideShortcutsOnReportDropdown)
local FFlagReportFocusNavIEMButtons = require(RobloxGui.Modules.AbuseReportMenu.Flags.FFlagReportFocusNavIEMButtons)
local FFlagReportFocusNavCloseButton = require(RobloxGui.Modules.AbuseReportMenu.Flags.FFlagReportFocusNavCloseButton)
local FFlagStandardizeSafetyIcon = SharedFlags.FFlagStandardizeSafetyIcon
local shouldDisableDefaultScroll = game:DefineFastFlag("SwitchOverToAbuseReportMenuV2", false)

local function Initialize()
	local SettingsPageFactory = require(RobloxGui.Modules.Settings.SettingsPageFactory)
	local newPage = SettingsPageFactory:CreateNewPage()

	function newPage._onHiddenCallback() end
	function newPage._onDisplayedCallback() end
	function newPage._onDisplayingCallback() end
	function newPage._onSettingsHiddenCallback() end
	function newPage._setNextPlayerToReportCallback() end
	function newPage._onMenuWidthChange() end

	function newPage:SetHub(hubRef)
		newPage.HubRef = hubRef

		newPage.HubRef.SettingsShowSignal:connect(function(flag)
			if not flag then
				newPage:onSettingsHidden()
			end
		end)

		return newPage
	end

	function newPage:showAlert(p, p2, fn)
		Utility:ShowAlert(p, p2, newPage.HubRef, fn)
	end

	function newPage:showReportSentPage(p)
		newPage.HubRef.ReportSentPageV2:ShowReportedPlayer(p, true)
	end

	function newPage:HideMenu()
		newPage.HubRef:SetVisibility(false, true)
	end

	function newPage:ShowMenu()
		newPage.HubRef:SetVisibility(true, true, newPage, nil, "ScreenshotUnhide")
	end

	function newPage:onHidden()
		newPage._onHiddenCallback()
	end

	function newPage:onSettingsHidden()
		newPage._onSettingsHiddenCallback()
	end

	function newPage:onDisplayed()
		newPage._onDisplayedCallback()
	end

	function newPage:onDisplaying()
		newPage._onDisplayingCallback()
	end

	function newPage:setNextPlayerToReport(nextPlayerToReport)
		newPage._setNextPlayerToReportCallback(nextPlayerToReport)
	end

	newPage.TabHeader.Name = "ReportAbuseTab"
	local iconsactionsfeedback = uiblox["icons/actions/feedback"]
	if FFlagStandardizeSafetyIcon then
		iconsactionsfeedback = {
			name = IconName.Flag,
			variant = IconVariant.Regular,
		}
	end
	newPage.TabHeader.TabLabel.Icon.Text = iconsactionsfeedback.name
	newPage.TabHeader.TabLabel.Icon.FontFace = BuilderIcons.Font[iconsactionsfeedback.variant]
	newPage.TabHeader.TabLabel.Title.Text = "Report"

	newPage.Page.Name = "ReportAbuseMenuNewContainerPage"
	newPage.ShouldShowBottomBar = not isSideSheetEnabled
	newPage.ShouldShowHubBar = true
	newPage.ShouldDisableDefaultScroll = shouldDisableDefaultScroll

	local element = Roact.createElement(
		if shouldDisableDefaultScroll then AbuseReportMenuV2 else LegacyAbuseReportMenu,
		{
			hideReportTab = function()
				newPage:HideMenu()
			end,
			showReportTab = function()
				newPage:ShowMenu()
			end,
			registerOnReportTabHidden = function(onHiddenCallback)
				newPage._onHiddenCallback = onHiddenCallback
			end,
			registerOnReportTabDisplayed = function(onDisplayedCallback)
				newPage._onDisplayedCallback = onDisplayedCallback
			end,
			registerOnReportTabDisplaying = function(onDisplayingCallback)
				newPage._onDisplayingCallback = onDisplayingCallback
			end,
			registerOnMenuWidthChange = function(onMenuWidthChange)
				newPage._onMenuWidthChange = onMenuWidthChange
			end,
			registerSetNextPlayerToReport = function(setNextPlayerToReportCallback)
				newPage._setNextPlayerToReportCallback = setNextPlayerToReportCallback
			end,
			registerOnSettingsHidden = function(onSettingsHiddenCallback)
				newPage._onSettingsHiddenCallback = onSettingsHiddenCallback
			end,
			showReportSentPage = function(self)
				newPage:showReportSentPage(self)
			end,
			onReportComplete = function(p)
				if FFlagInExperienceReportClosingBugfix and enabled then
					Service:setShortcutBar(nil)
				end
				newPage:showAlert(p, "Ok", function()
					newPage:HideMenu()
				end)
			end,
			onDropdownMenuOpenChange = if FFlagHideShortcutsOnReportDropdown and enabled
				then function(p)
					Service:setHideShortcutBar("InExperienceReportDropdown", p)
				end
				else nil,

			getSettingsHubRef = if FFlagReportFocusNavIEMButtons or FFlagReportFocusNavCloseButton
				then function()
					return newPage.HubRef
				end
				else nil,
		}
	)

	Roact.mount(element, newPage.Page, "AbuseReportMenu")

	newPage.Page.Size = UDim2.new(1, 0, 0, 0)
	newPage.Page.AutomaticSize = Enum.AutomaticSize.Y

	newPage.Page:GetPropertyChangedSignal("AbsolutePosition"):Connect(function()
		newPage._onMenuWidthChange(newPage.Page.AbsoluteSize.X)
	end)

	return newPage
end

local ReportAbuseMenuContainerPage = Initialize()

ReportAbuseMenuContainerPage.Displayed.Event:connect(function()
	ReportAbuseMenuContainerPage:onDisplayed()
end)

ReportAbuseMenuContainerPage.Displaying.Event:connect(function()
	ReportAbuseMenuContainerPage:onDisplaying()
end)

ReportAbuseMenuContainerPage.Hidden.Event:connect(function()
	ReportAbuseMenuContainerPage:onHidden()
end)

function ReportAbuseMenuContainerPage:ReportPlayer(nextPlayerToReport, p)
	if nextPlayerToReport then
		ReportAbuseAnalytics:startAbuseReportSession(p)
		ReportAbuseMenuContainerPage:setNextPlayerToReport(nextPlayerToReport)

		if ReportAbuseMenuContainerPage.HubRef:GetVisibility() then
			ReportAbuseMenuContainerPage.HubRef:SwitchToPage(ReportAbuseMenuContainerPage, false, nil, nil, nil, {
				entrypoint = ReportAbuseAnalytics:getAbuseReportSessionEntryPoint(),
			})
		else
			ReportAbuseMenuContainerPage.HubRef:SetVisibility(true, false, ReportAbuseMenuContainerPage)
		end
	end
end

return ReportAbuseMenuContainerPage