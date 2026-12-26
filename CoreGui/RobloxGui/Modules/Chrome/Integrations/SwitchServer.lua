local Chrome = script:FindFirstAncestor("Chrome")
local CorePackages = game:GetService("CorePackages")

local Service = require(Chrome.Service)
local CommonIcon = require(Chrome.Integrations.CommonIcon)
local Chrome2 = require(CorePackages.Workspace.Packages.Chrome)
local SideSheetOpenBehavior = Chrome2.Enums.SideSheetOpenBehavior
local SideSheetPlacement = Chrome2.Enums.SideSheetPlacement

local FFlagKeepSideSheetOpenBesideMenu = require(CorePackages.Workspace.Packages.SharedFlags).FFlagKeepSideSheetOpenBesideMenu
local Constants = require(Chrome.ChromeShared.Unibar.Constants)
local ChromeUtils = require(Chrome.ChromeShared.Service.ChromeUtils)
local MappedSignal = ChromeUtils.MappedSignal

local SwitchServer = require(CorePackages.Workspace.Packages.SwitchServer)
local GetSwitchServerStore = SwitchServer.GetSwitchServerStore
local constants = SwitchServer.Constants
local switchServerStore = GetSwitchServerStore(false)
local isPioneerLaunch = require(CorePackages.Workspace.Packages.PioneerUtils).isPioneerLaunch
local FFlagShowSwitchServerButton = require(CorePackages.Workspace.Packages.SharedFlags).FFlagShowSwitchServerButton

local AppCommonLib = require(CorePackages.Workspace.Packages.AppCommonLib)
local Signal = AppCommonLib.Signal
local SignalsUtils = require(CorePackages.Workspace.Packages.SignalsUtils)

local lastConfirmationOpen = false
local signal = Signal.new()
local mappedSignal = MappedSignal.new(signal, function()
	return lastConfirmationOpen
end)

SignalsUtils.createDetachedEffect(function(p)
	local confirmationOpen = switchServerStore.isConfirmationOpen(p)
	if lastConfirmationOpen ~= confirmationOpen then
		lastConfirmationOpen = confirmationOpen
		signal:fire()
	end
end)

local result = Service:register({
	initialAvailability = Service.AvailabilitySignal.Unavailable,
	id = Constants.SWITCH_SERVER_ID,
	label = constants.BUTTON.LABEL,
	sideSheetPlacement = if isPioneerLaunch() or FFlagShowSwitchServerButton
		then SideSheetPlacement.SessionAction
		else SideSheetPlacement.BelowFold,
	sideSheetOpenBehavior = if FFlagKeepSideSheetOpenBesideMenu then SideSheetOpenBehavior.CloseSheet else nil,
	activated = function()
		switchServerStore.setConfirmationOpen(true)
	end,
	isActivated = mappedSignal,
	components = {
		Icon = function(_)
			return CommonIcon("TwoLocationPinsConnectingArrow", nil, mappedSignal)
		end,
	},
})

SignalsUtils.createDetachedEffect(function(p)
	local shouldEnableSwitchServer = switchServerStore.shouldEnableSwitchServer(p)

	if shouldEnableSwitchServer or isPioneerLaunch() or FFlagShowSwitchServerButton then
		result.availability:available()
	else
		result.availability:unavailable()
	end
end)

return result