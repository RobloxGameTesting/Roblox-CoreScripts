local ContextActionService = game:GetService("ContextActionService")

local InExperienceSideSheet = script:FindFirstAncestor("InExperienceSideSheet")
local parent = InExperienceSideSheet.Parent

local Signals = require(parent.Signals)

local AnalyticsConstants = require(InExperienceSideSheet.Analytics.AnalyticsConstants)
local SidesheetAnalytics = require(InExperienceSideSheet.Analytics.SidesheetAnalytics)

local Enums = require(InExperienceSideSheet.Common.Enums)

local GetIntegrationsStore = require(InExperienceSideSheet.Stores.GetIntegrationsStore)

local closePeoplePageOpenedWithSideSheet = require(InExperienceSideSheet.Utils.closePeoplePageOpenedWithSideSheet)
local getSideSheetVisibility = require(InExperienceSideSheet.Utils.getSideSheetVisibility)
local toggleSideSheet = require(InExperienceSideSheet.Utils.toggleSideSheet)

local Flags = require(InExperienceSideSheet.Flags)
local SharedFlags = require(parent.SharedFlags)
local FFlagSideSheetOpenPeoplePage = Flags.FFlagSideSheetOpenPeoplePage
local FFlagShowSwitchServerButton = SharedFlags.FFlagShowSwitchServerButton
local isPioneerLaunch = require(parent.PioneerUtils).isPioneerLaunch

local function createActionBinding(keyCodes)
	local signal, setIsEnabled = Signals.createSignal(true)
	local signal2, setOnActivated = Signals.createSignal(function()
		return function() end
	end)

	return {
		keyCodes = keyCodes,
		getOnActivated = signal2,
		setOnActivated = setOnActivated,
		getIsEnabled = signal,
		setIsEnabled = setIsEnabled,
	}
end

local function createActionBindingsStore()
	local sessionActionBindings = {
		[Enums.ActionBinding.Leave] = createActionBinding({ Enum.KeyCode.L, Enum.KeyCode.ButtonX }),
		[Enums.ActionBinding.Respawn] = createActionBinding({ Enum.KeyCode.R, Enum.KeyCode.ButtonY }),
	}
	if FFlagShowSwitchServerButton or isPioneerLaunch() then
		sessionActionBindings[Enums.ActionBinding.SwitchServer] = createActionBinding(nil)
	end

	local effect = Signals.createEffect(function(p)
		local integrationsStore = GetIntegrationsStore(p)
		local sessionActionIntegrations = integrationsStore.getSessionActionIntegrations(p)

		for _, sessionActionIntegration in sessionActionIntegrations do
			local sessionActionBinding = sessionActionBindings[sessionActionIntegration.id]

			if sessionActionBinding then
				sessionActionBinding.setOnActivated(function()
					return function()
						sessionActionIntegration.activated()
						if FFlagSideSheetOpenPeoplePage then
							closePeoplePageOpenedWithSideSheet()
						end
						toggleSideSheet(false)
						SidesheetAnalytics.logSidesheetClosed(AnalyticsConstants.Source.ItemSelected)
					end
				end)
			end
		end
	end)

	local effect2 = Signals.createEffect(function(p)
		if getSideSheetVisibility(p) then
			for k, sessionActionBinding in sessionActionBindings do
				if (isPioneerLaunch() or FFlagShowSwitchServerButton) and sessionActionBinding.keyCodes == nil then
					continue
				end

				local function fn(_, userInputState, _)
					if userInputState == Enum.UserInputState.Begin then
						local fn2 = sessionActionBinding.getOnActivated()
						fn2()
					end
				end

				if sessionActionBinding.getIsEnabled(p) then
					ContextActionService:BindCoreAction(k, fn, false, unpack(sessionActionBinding.keyCodes))
				else
					ContextActionService:UnbindCoreAction(k)
				end
			end
		else
			for k in sessionActionBindings do
				ContextActionService:UnbindCoreAction(k)
			end
		end
	end)

	local function cleanUp()
		effect2()
		effect()
	end

	return {
		sessionActionBindings = sessionActionBindings,
		cleanUp = cleanUp,
	}
end

return createActionBindingsStore