local CorePackages = game:GetService("CorePackages")
local CoreGui = game:GetService("CoreGui")

local Chrome = script:FindFirstAncestor("Chrome")
local ChromeUtils = require(Chrome.ChromeShared.Service.ChromeUtils)
local MappedSignal = ChromeUtils.MappedSignal

local AppCommonLib = require(CorePackages.Workspace.Packages.AppCommonLib)
local Signal = AppCommonLib.Signal

local RobloxGui = CoreGui:WaitForChild("RobloxGui")

local FFlagRespawnChromeShortcutTelemetry = require(Chrome.Flags.FFlagRespawnChromeShortcutTelemetry)

local isName = false
local signal = Signal.new()
local mappedSignal = MappedSignal.new(signal, function()
	return isName
end)

task.defer(function()
	local SettingsHub = require(RobloxGui.Modules.Settings.SettingsHub)
	SettingsHub.CurrentPageSignal:connect(function(name)
		isName = name == SettingsHub.Instance.ResetCharacterPage.Page.Name
		signal:fire()
	end)
end)

local function respawnPage(p)
	local SettingsHub = require(RobloxGui.Modules.Settings.SettingsHub)
	local resetCharacterPage = SettingsHub.Instance.ResetCharacterPage
	local function switchToRespawnPage() -- 2 equivalent calls inferred from this helper
		local v = {
			used_shortcut = if p then p.usedShortcut else nil,
		}
		SettingsHub.Instance:SwitchToPage(resetCharacterPage, true, nil, nil, nil, v)
	end

	if SettingsHub:GetVisibility() then
		if isName then
			SettingsHub:SetVisibility(false)
		elseif FFlagRespawnChromeShortcutTelemetry then
			switchToRespawnPage() -- inferred equivalent call
		else
			SettingsHub.Instance:SwitchToPage(resetCharacterPage, true)
		end
	elseif FFlagRespawnChromeShortcutTelemetry then
		SettingsHub:SetVisibility(true)
		switchToRespawnPage() -- inferred equivalent call
	else
		SettingsHub:SetVisibility(true, false, resetCharacterPage)
	end
end

return {
	respawnPageOpenSignal = mappedSignal,
	respawnPage = respawnPage,
}