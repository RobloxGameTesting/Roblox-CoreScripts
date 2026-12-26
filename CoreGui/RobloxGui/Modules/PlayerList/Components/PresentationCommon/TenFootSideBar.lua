local CorePackages = game:GetService("CorePackages")
local CoreGui = game:GetService("CoreGui")
local Players = game:GetService("Players")
local GuiService = game:GetService("GuiService")
local RunService = game:GetService("RunService")

local Roact = require(CorePackages.Packages.Roact)
local RoactRodux = require(CorePackages.Packages.RoactRodux)

local parent = script.Parent.Parent
local parent2 = parent.Parent
local ClosePlayerDropDown = require(parent2.Actions.ClosePlayerDropDown)
local SetPlayerListVisibility = require(parent2.Actions.SetPlayerListVisibility)

local isNewInGameMenuEnabled = require(CoreGui.RobloxGui.Modules.isNewInGameMenuEnabled)

local RobloxGui = CoreGui:WaitForChild("RobloxGui")

local TenFootSideBar = Roact.PureComponent:extend("TenFootSideBar")

function TenFootSideBar:init()
	self.sideBar = nil
end

function TenFootSideBar:render()
	return nil
end

function TenFootSideBar:openSidebar(selectedPlayer)
	local flag = not RunService:IsStudio() and selectedPlayer ~= Players.LocalPlayer

	if not flag then
		self.props.closeSideBar()
		return
	end

	local selectedCoreObject = GuiService.SelectedCoreObject
	local screenManager = RobloxGui.Modules:FindFirstChild("ScreenManager") or RobloxGui.Modules.Shell.ScreenManager
	local module = require(screenManager)
	local localizedStrings = RobloxGui.Modules:FindFirstChild("LocalizedStrings")
		or RobloxGui.Modules.Shell.LocalizedStrings
	local module2 = require(localizedStrings)

	if not self.sideBar then
		local sideBar = RobloxGui.Modules:FindFirstChild("SideBar") or RobloxGui.Modules.Shell.SideBar
		local module3 = require(sideBar)
		self.sideBar = module3()
	end

	self.sideBar:RemoveAllItems()

	if flag then
		local locStringUA = module2:LocStringUA("Xbox.Old.ReportPlayer")
		self.sideBar:AddItem(locStringUA, function()
			self.props.closePlayerList()
			GuiService.SelectedCoreObject = nil
			if isNewInGameMenuEnabled() then
				local InGameMenuInit = require(RobloxGui.Modules.InGameMenuInit)
				InGameMenuInit.openReportDialog(selectedPlayer, self.__componentName)
			else
				local ReportAbuseMenuContainerPage = require(RobloxGui.Modules.Settings.Pages.ReportAbuseMenuContainerPage)
				ReportAbuseMenuContainerPage:ReportPlayer(selectedPlayer, self.__componentName)
			end
		end)
	end

	local closedConnection

	closedConnection = self.sideBar.Closed:connect(function()
		closedConnection:disconnect()
		self.props.closeSideBar()
		if self.props.playerListVisible then
			if selectedCoreObject and selectedCoreObject.Parent then
				GuiService.SelectedCoreObject = selectedCoreObject
			else
				self.props.closePlayerList()
				self.props.openPlayerList()
			end
		end
	end)

	module:OpenScreen(self.sideBar, false)
end

function TenFootSideBar:didMount()
	if self.props.sideBarVisible then
		self:openSidebar(self.props.selectedPlayer)
	end
end

function TenFootSideBar:didUpdate(p)
	if self.props.sideBarVisible and self.props.sideBarVisible ~= p.sideBarVisible then
		self:openSidebar(self.props.selectedPlayer)
	end
end

local function mapStateToProps(props)
	return {
		selectedPlayer = props.playerDropDown.selectedPlayer,
		sideBarVisible = props.displayOptions.isTenFootInterface and props.playerDropDown.isVisible,
		playerListVisible = props.displayOptions.isVisible,
	}
end

local function mapDispatchToProps(callback)
	return {
		closeSideBar = function()
			return callback(ClosePlayerDropDown())
		end,

		closePlayerList = function()
			return callback(SetPlayerListVisibility(false))
		end,

		openPlayerList = function()
			return callback(SetPlayerListVisibility(true))
		end,
	}
end

return RoactRodux.connect(mapStateToProps, mapDispatchToProps)(TenFootSideBar)