local CorePackages = game:GetService("CorePackages")
local VRService = game:GetService("VRService")
local GuiService = game:GetService("GuiService")

local Rodux = require(CorePackages.Packages.Rodux)
local Cryo = require(CorePackages.Packages.Cryo)

local parent = script.Parent.Parent

local Actions = script.Parent.Parent.Actions
local SetPlayerListVisibility = require(Actions.SetPlayerListVisibility)
local SetPlayerListEnabled = require(Actions.SetPlayerListEnabled)
local SetTempHideKey = require(Actions.SetTempHideKey)
local SetPerformanceStatsVisible = require(Actions.SetPerformanceStatsVisible)
local SetSmallTouchDevice = require(Actions.SetSmallTouchDevice)
local SetTenFootInterface = require(Actions.SetTenFootInterface)
local SetInspectMenuEnabled = require(Actions.SetInspectMenuEnabled)
local SetIsUsingGamepad = require(Actions.SetIsUsingGamepad)
local SetHasPermissionToVoiceChat = require(Actions.SetHasPermissionToVoiceChat)
local SetMinimized = require(Actions.SetMinimized)
local SetSubjectToChinaPolicies = require(Actions.SetSubjectToChinaPolicies)

local FFlagPlayerListPersistVisibility = require(parent.Flags.FFlagPlayerListPersistVisibility)

local gameSettings = if FFlagPlayerListPersistVisibility then UserSettings().GameSettings else nil

local v = {
	isMinimized = false,
	setVisible = false,
	isVisible = true,
	isSmallTouchDevice = false,
	performanceStatsVisible = false,
	vrEnabled = VRService.VREnabled,
	inspectMenuEnabled = GuiService:GetInspectMenuEnabled(),
	playerlistCoreGuiEnabled = true,
	isTenFootInterface = false,
	isUsingGamepad = false,
	hasPermissionToVoiceChat = false,
	tempHideKeys = {},
	subjectToChinaPolicies = true,
}

local function updateIsVisible(state) -- 5 equivalent calls inferred from this helper
	state.isVisible = state.setVisible

	if not state.isTenFootInterface then
		state.isVisible = state.isVisible
	end

	state.isVisible = state.isVisible and Cryo.isEmpty(state.tempHideKeys)
	return state
end

local reducer = Rodux.createReducer(v, {
	[SetPlayerListVisibility.name] = function(p, p2)
		if FFlagPlayerListPersistVisibility and not p.isSmallTouchDevice and not p.isTenFootInterface then
			gameSettings.PlayerListVisible = p2.isVisible
		end

		local joined = Cryo.Dictionary.join(p, { setVisible = p2.isVisible })
		updateIsVisible(joined) -- inferred equivalent call
		return joined
	end,

	[SetPlayerListEnabled.name] = function(p, p2)
		local setVisible

		if not p2.isEnabled then
			setVisible = false
		end
		local joined = Cryo.Dictionary.join(p, {
			playerlistCoreGuiEnabled = p2.isEnabled,
			setVisible = setVisible,
		})
		updateIsVisible(joined) -- inferred equivalent call
		return joined
	end,

	[SetTempHideKey.name] = function(p, p2)
		local v = p2.tempHideValue
		if v == nil then
			v = Cryo.None
		end
		local joined = Cryo.Dictionary.join(p, {
			tempHideKeys = Cryo.Dictionary.join(p.tempHideKeys, { [p2.tempHideKey] = v }),
		})
		updateIsVisible(joined) -- inferred equivalent call
		return joined
	end,

	[SetPerformanceStatsVisible.name] = function(p, p2)
		return Cryo.Dictionary.join(p, { performanceStatsVisible = p2.isVisible })
	end,

	[SetSmallTouchDevice.name] = function(p, p2)
		local joined = Cryo.Dictionary.join(p, { isSmallTouchDevice = p2.isSmallTouchDevice })
		updateIsVisible(joined) -- inferred equivalent call
		return joined
	end,

	[SetTenFootInterface.name] = function(p, p2)
		local setVisible = p.setVisible
		if p2.isTenFootInterface then
			setVisible = false
		end
		local joined = Cryo.Dictionary.join(p, {
			isTenFootInterface = p2.isTenFootInterface,
			setVisible = setVisible,
		})
		updateIsVisible(joined) -- inferred equivalent call
		return joined
	end,

	[SetInspectMenuEnabled.name] = function(p, p2)
		return Cryo.Dictionary.join(p, { inspectMenuEnabled = p2.enabled })
	end,

	[SetIsUsingGamepad.name] = function(p, p2)
		return Cryo.Dictionary.join(p, { isUsingGamepad = p2.isUsingGamepad })
	end,

	[SetHasPermissionToVoiceChat.name] = function(p, p2)
		return Cryo.Dictionary.join(p, { hasPermissionToVoiceChat = p2.hasPermissionToVoiceChat })
	end,

	[SetMinimized.name] = function(p, p2)
		return Cryo.Dictionary.join(p, { isMinimized = p2.isMinimized })
	end,

	[SetSubjectToChinaPolicies.name] = function(p, p2)
		return Cryo.Dictionary.join(p, { subjectToChinaPolicies = p2.subjectToChinaPolicies })
	end,
})

return reducer