local Chrome = script:FindFirstAncestor("Chrome")

local CorePackages = game:GetService("CorePackages")

local Enabled = require(CorePackages.Workspace.Packages.Chrome).Enabled
if not Enabled() then
	return nil
end

local Service = require(Chrome.Service)
local Constants = require(Chrome.Integrations.Party.Constants)
local isConnectUnibarEnabled = require(Chrome.Integrations.Connect.isConnectUnibarEnabled)

local isInExperienceUIVREnabled = require(CorePackages.Workspace.Packages.SharedExperimentDefinition).isInExperienceUIVREnabled
local ConfigureShortcuts = require(Chrome.ChromeShared.Shortcuts.ConfigureShortcuts)
local buildMenuOrder = require(Chrome.ChromeShared.Unibar.buildMenuOrder)

local SharedFlags = require(CorePackages.Workspace.Packages.SharedFlags)
local GetFFlagDebugEnableUnibarDummyIntegrations = SharedFlags.GetFFlagDebugEnableUnibarDummyIntegrations
local FFlagEnableConsoleExpControls = SharedFlags.FFlagEnableConsoleExpControls
local FFlagAppNavMyStatsTab = SharedFlags.FFlagAppNavMyStatsTab
local FFlagUnibarCapturesToggle = require(Chrome.Flags.FFlagUnibarCapturesToggle)
local isPioneerLaunch = require(CorePackages.Workspace.Packages.PioneerUtils).isPioneerLaunch

local isSpatial = require(CorePackages.Workspace.Packages.AppCommonLib).isSpatial

local function initializeIntegrations() -- 1 equivalent call inferred from this helper
	require(Chrome.Integrations)
end

local function fn() -- 1 equivalent call inferred from this helper
	ConfigureShortcuts()
end

local function configureUnibar()
	local menuOrder = buildMenuOrder()

	local list = { "nine_dot", "chat", "toggle_mic_mute" }
	table.insert(list, 3, "join_voice")

	if GetFFlagDebugEnableUnibarDummyIntegrations() then
		table.insert(list, "dummy_window")
		table.insert(list, "dummy_window_2")
	end

	if isConnectUnibarEnabled() then
		table.insert(list, "party_entrypoint")
	end

	local index = table.find(list, "toggle_mic_mute")
	if index then
		table.insert(list, index, Constants.TOGGLE_MIC_INTEGRATION_ID)
	end

	if FFlagAppNavMyStatsTab then
		table.insert(list, "assistant_build")
	end

	if FFlagUnibarCapturesToggle and not (isInExperienceUIVREnabled and isSpatial() or isPioneerLaunch()) then
		local index2 = table.find(list, "toggle_mic_mute")
		if index2 then
			table.insert(list, index2 + 1, "captures_unibar_toggle")
		end
	end

	if isInExperienceUIVREnabled and isSpatial() then
		local list2 = { "vr_toggle_button", "vr_safety_bubble" }
		Service:configureMenu({ list2, list })
	else
		Service:configureMenu({ list })
	end

	Service:configureSubMenu("nine_dot", menuOrder)
end

initializeIntegrations() -- inferred equivalent call

if FFlagEnableConsoleExpControls then
	fn() -- inferred equivalent call
end
configureUnibar()

return nil