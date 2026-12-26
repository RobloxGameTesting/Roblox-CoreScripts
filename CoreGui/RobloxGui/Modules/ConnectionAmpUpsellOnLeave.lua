local CoreGui = game:GetService("CoreGui")
local CorePackages = game:GetService("CorePackages")
local HttpRbxApiService = game:GetService("HttpRbxApiService")
local HttpService = game:GetService("HttpService")
local TelemetryService = game:GetService("TelemetryService")

local SharedFlags = require(CorePackages.Workspace.Packages.SharedFlags)
local FStringLuaAppPlayButtonAgeCheckAmpFeatureName = SharedFlags.FStringLuaAppPlayButtonAgeCheckAmpFeatureName
local FStringLuaAppPlayButtonAgeCheckAmpNameSpace = SharedFlags.FStringLuaAppPlayButtonAgeCheckAmpNameSpace
local FFlagConnectionUpsellAnalytics = SharedFlags.FFlagConnectionUpsellAnalytics
local FFlagPioneerLeaveOnInExpFaeDownAge = SharedFlags.FFlagPioneerLeaveOnInExpFaeDownAge
local Url = require(CorePackages.Workspace.Packages.CoreScriptsCommon).Url

local maybeLeavePioneerOnFaeDownAge = require(CorePackages.Workspace.Packages.PioneerUtils.maybeLeavePioneerOnFaeDownAge)

local PlacelaunchAgeVerificationRequired
local PlacelaunchParentalApprovalRequired
pcall(function()
	PlacelaunchAgeVerificationRequired = Enum.ConnectionError.PlacelaunchAgeVerificationRequired
	PlacelaunchParentalApprovalRequired = Enum.ConnectionError.PlacelaunchParentalApprovalRequired
end)

local function logTelemetry(p, selectedItem)
	TelemetryService:LogCounter(p, { customFields = { selectedItem = selectedItem } }, 1)
end

local function fetchUniverseIdFromPlaceIdYielding(p: number)
	local text = string.format("%suniverses/v1/places/%d/universe", Url.APIS_URL, p)
	local success, asyncFullUrl = pcall(HttpRbxApiService.GetAsyncFullUrl, HttpRbxApiService, text)
	if not success or type(asyncFullUrl) ~= "string" then
		return nil
	end
	local success2, result = pcall(HttpService.JSONDecode, HttpService, asyncFullUrl)
	if not success2 or type(result) ~= "table" then
		return nil
	end
	local universeId = result.universeId
	if type(universeId) ~= "number" or universeId <= 0 then
		return nil
	end
	return universeId
end

local v = if FFlagConnectionUpsellAnalytics
	then {
		eventName = "unlockPlayIntent",
		backends = { "EventIngest" },
		throttlingPercentage = game:DefineFastInt("ConnectionAmpUnlockPlayIntentThrottleHundredthsPercent", 10000),
		lastUpdated = { 2026, 5, 11 },
		description = "Fired when a user clicks Continue on an AMP age check / parental approval upsell from a game-join flow.",
	}
	else nil

local v2 = if FFlagConnectionUpsellAnalytics
	then {
		eventName = "gameJoinUpsellImpression",
		backends = { "EventIngest" },
		throttlingPercentage = game:DefineFastInt(
			"ConnectionAmpGameJoinUpsellImpressionThrottleHundredthsPercent",
			10000
		),
		lastUpdated = { 2026, 5, 11 },
		description = "Fired when an AMP age check / parental approval upsell is shown during a game-join flow.",
	}
	else nil

local standardizedFields = if FFlagConnectionUpsellAnalytics
	then { Enum.TelemetryStandardizedField.AddSessionInfo, Enum.TelemetryStandardizedField.AddOsInfo }
	else nil

local v3 = if FFlagConnectionUpsellAnalytics
	then {
		upsellName = "AgeCheckRequired",
		playabilityStatus = "ContextualPlayabilityAgeCheckRequired",
		missingPlaceIdItem = "AmpAgeCheckMissingPlaceId",
		universeIdLookupFailedItem = "AgeCheckImpressionUniverseIdLookupFailed",
	}
	else nil

local v4 = if FFlagConnectionUpsellAnalytics
	then {
		upsellName = "ParentApprovalRequired",
		playabilityStatus = "ContextualPlayabilityRequireParentApproval",
		missingPlaceIdItem = "AmpParentApprovalMissingPlaceId",
		universeIdLookupFailedItem = "ParentApprovalImpressionUniverseIdLookupFailed",
	}
	else nil

local v5 = if FFlagConnectionUpsellAnalytics then {} else nil

local fn = if FFlagConnectionUpsellAnalytics
	then function(p, eventContext: string, p2, universeId: string)
		TelemetryService:LogEvent(p2, {
			eventContext = eventContext,
			standardizedFields = standardizedFields,
			customFields = {
				universeId = universeId,
				upsellName = p.upsellName,
				playabilityStatus = p.playabilityStatus,
			},
		})
	end
	else nil

local fn2 = if FFlagConnectionUpsellAnalytics
	then function(p, key: number, kind: string)
		local kind2 = kind ~= "" and kind or v5[key] or ""
		if kind and kind ~= "" then
			v5[key] = kind
		end
		fn(p, "GameJoin", v, kind2)
	end
	else nil

local fn3 = if FFlagConnectionUpsellAnalytics
	then function(p, data, key: number)
		if not key or key == 0 then
			logTelemetry(p, data.missingPlaceIdItem)
			return
		end
		local entry = v5[key]
		if entry then
			fn(data, data.upsellName, v2, entry)
			return
		end
		task.spawn(function()
			local universeIdFromPlaceIdYielding = fetchUniverseIdFromPlaceIdYielding(key)
			local text = if universeIdFromPlaceIdYielding then tostring(universeIdFromPlaceIdYielding) else ""
			if universeIdFromPlaceIdYielding then
				v5[key] = text
			else
				logTelemetry(p, data.universeIdLookupFailedItem)
			end
			fn(data, data.upsellName, v2, text)
		end)
	end
	else nil

local fireImpressionAgeCheck = if FFlagConnectionUpsellAnalytics
	then function(p, p2: number)
		fn3(p, v3, p2)
	end
	else nil

local fireImpressionParentalApproval = if FFlagConnectionUpsellAnalytics
	then function(p, p2: number)
		fn3(p, v4, p2)
	end
	else nil

local function loadAmpUpsell() -- 1 equivalent call inferred from this helper
	local success, AmpUpsell = pcall(require, CorePackages.Workspace.Packages.AmpUpsell)
	return if success then AmpUpsell else nil
end

local function loadCoreScriptsApolloClient() -- 1 equivalent call inferred from this helper
	local success, ApolloClient = pcall(require, CoreGui.RobloxGui.Modules.ApolloClient)
	return if success then ApolloClient else nil
end

local function openWizardThenReconnect(p, callback, p2, p3, p4, p5, p6, p7, selectedItem)
	logTelemetry(p, selectedItem)
	local ampUpsell = loadAmpUpsell() -- inferred equivalent call
	if not ampUpsell then
		logTelemetry(p, "AmpWizardLoadFailed")
		return
	end
	local coreScriptsApolloClient = loadCoreScriptsApolloClient() -- inferred equivalent call
	if not coreScriptsApolloClient then
		logTelemetry(p, "AmpWizardApolloLoadFailed")
		return
	end

	local success = pcall(function()
		ampUpsell.InExpAmpWizardController.OpenAmpWizardContainerInExp(
			p3,
			function(granted, dict)
				local isGranted = granted == ampUpsell.AmpEnums.AccessResponseEnum.Granted
				if isGranted then
					logTelemetry(p, "AmpWizardGrantedReconnect")
					if not FFlagPioneerLeaveOnInExpFaeDownAge then
						callback()
					end
				else
					logTelemetry(p, "AmpWizardNotGranted")
				end

				if FFlagPioneerLeaveOnInExpFaeDownAge then
					local ampEnums = ampUpsell.AmpEnums
					local isSuccess = dict ~= nil
						and dict[ampEnums.ActionTypeEnum.AgeEstimation] == ampEnums.ActionStatusEnum.Success
					maybeLeavePioneerOnFaeDownAge(isSuccess, function()
						if isGranted then
							callback()
						end
					end)
				end
			end,
			p6,
			p5,
			p7,
			p4,
			coreScriptsApolloClient,
			p2,
			true
		)
	end)

	if not success then
		logTelemetry(p, "AmpWizardOpenError")
	end
end

local function createAgeCheckCallback(seconds, callback, p: number)
	local v = p + 1
	return function()
		if FFlagConnectionUpsellAnalytics then
			fn2(v3, game.PlaceId, "")
		end
		openWizardThenReconnect(
			seconds,
			callback,
			v,
			FStringLuaAppPlayButtonAgeCheckAmpFeatureName,
			FStringLuaAppPlayButtonAgeCheckAmpNameSpace,
			"gameJoinAgeCheckRequired",
			nil,
			nil,
			"AmpAgeCheckOpened"
		)
	end
end

local function createParentalApprovalCallback(p, callback, p2: number)
	local v = p2 + 1
	return function()
		local placeId = game.PlaceId
		if not placeId or placeId == 0 then
			logTelemetry(p, "AmpParentApprovalMissingPlaceId")
			return
		end

		task.spawn(function()
			local universeId = fetchUniverseIdFromPlaceIdYielding(placeId)

			if FFlagConnectionUpsellAnalytics then
				local text = if universeId then tostring(universeId) else ""
				fn2(v4, placeId, text)
			end

			if not universeId then
				logTelemetry(p, "AmpParentApprovalUniverseIdLookupFailed")
				return
			end
			openWizardThenReconnect(
				p,
				callback,
				v,
				"CanApproveExperience",
				nil,
				"gameJoinContentMaturityLock",
				{
					universeId = tostring(universeId),
					experienceManagementAction = "Approve",
				},
				nil,
				"AmpParentApprovalOpened"
			)
		end)
	end
end

return {
	PrimaryButtonText = "Continue",
	PrimaryButtonLocalizationKey = "InGame.ConnectionError.Action.Continue",
	AgeVerificationRequiredEnum = PlacelaunchAgeVerificationRequired,
	ParentalApprovalRequiredEnum = PlacelaunchParentalApprovalRequired,
	createAgeCheckCallback = createAgeCheckCallback,
	createParentalApprovalCallback = createParentalApprovalCallback,
	fireImpressionAgeCheck = fireImpressionAgeCheck,
	fireImpressionParentalApproval = fireImpressionParentalApproval,
}