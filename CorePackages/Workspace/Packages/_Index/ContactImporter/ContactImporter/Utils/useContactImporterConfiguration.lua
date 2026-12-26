local parent = script.Parent.Parent
local dependencies = require(parent.dependencies)
local parent2 = parent.Parent

local useSelector = dependencies.useSelector
local useSignalState = require(parent2.SignalsReact).useSignalState
local getContactImporterParams = require(script.Parent.getContactImporterParams)
local useUiModeInfo = require(parent2.RobloxAppHooks).useUiModeInfo
local UiMode = require(parent2.RobloxAppEnums).UiMode
local FFlagUseSignalsForIsLocalUserSoothsayer = require(parent2.SharedFlags).FFlagUseSignalsForIsLocalUserSoothsayer

local getIsLocalUserSoothsayerStore = if FFlagUseSignalsForIsLocalUserSoothsayer
	then require(parent2.IsLocalUserSoothsayerStore).GetIsLocalUserSoothsayerStore
	else nil

return function(p)
	local v = if FFlagUseSignalsForIsLocalUserSoothsayer
		then useSignalState(getIsLocalUserSoothsayerStore(false).getIsLocalUserSoothsayer)
		else useSelector(function(p)
			return p.IsLocalUserSoothsayer
		end)
	local result = useSelector(getContactImporterParams)

	local uiModeInfo = useUiModeInfo()
	local shouldShowContactImporterFeature, policyIsEnabled

	if uiModeInfo.uiMode ~= UiMode.TenFoot and v then
		policyIsEnabled = true
		shouldShowContactImporterFeature = true
	else
		policyIsEnabled = p.policyIsEnabled
		shouldShowContactImporterFeature = result.shouldShowContactImporterFeature
	end

	local shouldShowContactImporter = policyIsEnabled and shouldShowContactImporterFeature
	return {
		shouldFetchContactImporterData = policyIsEnabled or false,
		shouldShowContactImporter = shouldShowContactImporter or false,
		shouldShowContactImporterModal = shouldShowContactImporter and result.shouldShowContactImporterUpsellModal
			or false,
	}
end