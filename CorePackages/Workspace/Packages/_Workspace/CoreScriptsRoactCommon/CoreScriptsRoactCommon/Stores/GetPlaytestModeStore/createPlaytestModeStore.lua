local AppStorageService = game:GetService("AppStorageService")
local RunService = game:GetService("RunService")

local CoreScriptsRoactCommon = script:FindFirstAncestor("CoreScriptsRoactCommon")
local parent = CoreScriptsRoactCommon.Parent

local Signals = require(parent.Signals)
local createSignal = Signals.createSignal

local IsPrivatePlaytester = require(parent.DataHydration.IsPrivatePlaytester)
local getIsPrivatePlaytesterStore = IsPrivatePlaytester.getIsPrivatePlaytesterStore

local UniverseConfiguration = require(parent.DataHydration.UniverseConfiguration)
local getUniverseConfigurationStore = UniverseConfiguration.getUniverseConfigurationStore
local PrivacyType = UniverseConfiguration.PrivacyType

local PlaytestModeAnalytics = require(CoreScriptsRoactCommon.Analytics.PlaytestModeAnalytics)

local BuildModeLaunch = require(parent.BuildExperiencePlaytestLaunch.BuildModeLaunch)

local defineFastFlag = game:DefineFastFlag("DebugEnablePlaytestMode", false)
local FFlagPlaytestModeExcludeBuildMode = require(CoreScriptsRoactCommon.Flags.FFlagPlaytestModeExcludeBuildMode)
local FFlagPlaytestModeExcludeStudio = require(CoreScriptsRoactCommon.Flags.FFlagPlaytestModeExcludeStudio)
local FFlagPlaytestModeIncludeTeamTest = require(CoreScriptsRoactCommon.Flags.FFlagPlaytestModeIncludeTeamTest)
local FFlagPlaytestModeTooltipOncePerWeek = require(parent.SharedFlags).FFlagPlaytestModeTooltipOncePerWeek

local FFlagPlaytestModeTooltipOnlyPrivateTesters = require(parent.SharedFlags).FFlagPlaytestModeTooltipOnlyPrivateTesters

return function()
	local signal, setHasEditAccess = createSignal(false)

	local function getHasTooltipCooldownExpired(): boolean
		local success, result = pcall(function()
			return AppStorageService:GetItem("PlaytestModeTooltipSeenAt")
		end)
		if not success or type(result) ~= "string" then
			return true
		end
		local number = tonumber(result)
		if number == nil then
			return true
		end
		return os.time() - number >= 604800
	end

	local function markTooltipSeen()
		pcall(function()
			AppStorageService:SetItem("PlaytestModeTooltipSeenAt", tostring(os.time()))
			AppStorageService:Flush()
		end)
	end

	local computed = Signals.createComputed(function(p): boolean
		local isPrivatePlaytesterStore = getIsPrivatePlaytesterStore(p)
		local data = isPrivatePlaytesterStore.getAndFetch(game.GameId).data(p)
		return data ~= nil and data.isPlaytester == true
	end)

	local computed2 = Signals.createComputed(function(p): boolean
		local universeConfigurationStore = getUniverseConfigurationStore(p)
		local data = universeConfigurationStore.getAndFetchSummary(game.GameId).data(p)
		return data ~= nil and data.privacyType == PrivacyType.Private
	end)

	local computed3 = Signals.createComputed(function(p): boolean
		if defineFastFlag then
			return true
		end

		if FFlagPlaytestModeExcludeBuildMode and BuildModeLaunch:hasBuildMode() then
			return false
		end

		if FFlagPlaytestModeIncludeTeamTest and RunService:IsTeamTest() then
			if RunService:IsStudio() then
				PlaytestModeAnalytics.logPlaytestModeEnabled("studio_team_test")
			else
				PlaytestModeAnalytics.logPlaytestModeEnabled("team_test_server")
			end
			return true
		end

		if computed(p) then
			PlaytestModeAnalytics.logPlaytestModeEnabled("private_playtester")
			return true
		end

		if signal(p) and computed2(p) and (not FFlagPlaytestModeExcludeStudio or not RunService:IsStudio()) then
			PlaytestModeAnalytics.logPlaytestModeEnabled("private_game")
			return true
		end

		return false
	end)

	return {
		getIsPlaytestMode = computed3,
		getIsPrivatePlaytester = if FFlagPlaytestModeTooltipOnlyPrivateTesters then computed else nil,

		setHasEditAccess = setHasEditAccess,
		getHasTooltipCooldownExpired = if FFlagPlaytestModeTooltipOncePerWeek then getHasTooltipCooldownExpired else nil,

		markTooltipSeen = if FFlagPlaytestModeTooltipOncePerWeek then markTooltipSeen else nil,
	}
end