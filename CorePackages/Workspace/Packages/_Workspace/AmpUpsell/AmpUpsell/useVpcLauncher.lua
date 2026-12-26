local parent = script.Parent
local parent2 = parent.Parent

local React = require(parent2.React)
local useDispatch = require(parent2.RoactUtils).Hooks.RoactRodux.useDispatch
local SharedFlags = require(parent2.SharedFlags)
local Types = require(parent.Common.Types)
local GetFFlagEnableAmpVPCPrologue = require(parent.Flags.GetFFlagEnableAmpVPCPrologue)
local GetFFlagEnableReusableVPCPrologue = require(parent.Flags.GetFFlagEnableReusableVPCPrologue)

local function useVpcLauncher()
	local dispatch = useDispatch()
	local flag = game.GameId ~= 0

	return React.useCallback(function(data)
		local request, legacy = data.request, data.legacy
		local launchAmpUpsell
		if not flag and not data.inExperience and SharedFlags.FFlagEnableAmpV2Wizard then
			local appFeaturePolicies = require(parent2.UniversalAppPolicy).getAppFeaturePolicies()

			if
				appFeaturePolicies.getUseAmpV2WizardForVpc()
				and table.find(appFeaturePolicies.getAmpV2VpcExcludedRequestTypes(), request.requestType) == nil
			then
				local AmpV2Wizard = require(parent2.AmpV2Wizard)
				if AmpV2Wizard.FFlagAmpV2WizardTerminalOutcome then
					launchAmpUpsell = AmpV2Wizard.launchAmpUpsell
				end
			end
		end

		if launchAmpUpsell then
			local prologueOptions = legacy.prologueOptions
			local fFlagEnableAmpVPCPrologue = legacy.usePrologue == true and GetFFlagEnableAmpVPCPrologue()

			local config
			if fFlagEnableAmpVPCPrologue and GetFFlagEnableReusableVPCPrologue() and prologueOptions then
				config = prologueOptions.config
			end

			local odpEventUniverseId = if prologueOptions then prologueOptions.odpEventUniverseId else nil
			local universeId = if request.requestDetails then request.requestDetails.universeId else nil

			local isParentalEntrySettings = SharedFlags.FFlagLuaAppOdpPrologueAnalytics
				and (
					legacy.entryPointEventCtx == "parentalEntrySettings"
					or legacy.entryPointEventCtx == "gameJoinContentMaturityLock"
						and (
							odpEventUniverseId ~= nil and odpEventUniverseId ~= ""
							or universeId ~= nil and tostring(universeId) ~= ""
						)
				)

			return dispatch(launchAmpUpsell(
				{
					surface = data.surface or "AmpWizardContainer",
					odpEventContext = legacy.entryPointEventCtx,
					odpEventUniverseId = odpEventUniverseId,
					onEvent = function(p)
						if
							not fFlagEnableAmpVPCPrologue
							or isParentalEntrySettings
							or p.node ~= "Prologue"
							or prologueOptions == nil
						then
							return
						end
						if p.outcome == "ODP" or p.outcome == "Remote" then
							if prologueOptions.onConfirm then
								prologueOptions.onConfirm()
							end
						elseif p.outcome == "Cancel" and prologueOptions.onCancel then
							prologueOptions.onCancel()
						end
					end,
				},
				{
					flow = {
						name = "VPC",
						props = { requestType = request.requestType, requestDetails = request.requestDetails },
					},
					extraProps = {
						usePrologue = fFlagEnableAmpVPCPrologue,
						prologueCopy = if config and (config.titleText ~= nil or config.bodyText ~= nil or config.confirmText ~= nil)
							then {
								title = config.titleText,
								description = config.bodyText,
								confirmLabel = config.confirmText,
							}
							else nil,
					},
				},
				true
			)):andThen(function(p)
				data.onComplete(p)
				return p
			end)
		end
		local function onLegacyComplete(a, b)
			if data.popBeforeLegacyCompletion then
				if SharedFlags.FFlagSignalsNavP3Dispatch then
					require(parent2.RobloxAppNavigation).NavigationCommands.back(true)
				else
					dispatch(require(parent2.NavigationRodux).Thunks.NavigateBack(true))
				end
			end
			legacy.completionCallback(a, b)
		end
		if data.legacyUseStandalone then
			require(parent.Components.InExpAmpWizardController).OpenAmpWizardContainerInExp(
				legacy.featureName,
				onLegacyComplete,
				legacy.recourseData,
				legacy.entryPointEventCtx,
				legacy.extraParameters,
				legacy.nameSpace,
				nil,
				nil,
				nil,
				legacy.usePrologue,
				legacy.prologueOptions
			)
		else
			dispatch(
				require(parent.Common.OpenAmpWizardContainer)(
					legacy.featureName,
					onLegacyComplete,
					legacy.recourseData,
					legacy.entryPointEventCtx,
					legacy.extraParameters,
					legacy.nameSpace,
					nil,
					nil,
					nil,
					legacy.usePrologue,
					legacy.prologueOptions
				)
			)
		end
	end, { dispatch, flag })
end

return useVpcLauncher