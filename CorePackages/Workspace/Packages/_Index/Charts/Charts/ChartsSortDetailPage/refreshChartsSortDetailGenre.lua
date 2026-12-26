local Charts = script:FindFirstAncestor("Charts")
local parent = Charts.Parent

local Promise = require(parent.Promise)
local SduiSharedUtilities = require(parent.SduiSharedUtilities)
local getSduiApiStore = SduiSharedUtilities.getSduiApiStore
local getSduiClientPageScope = SduiSharedUtilities.getSduiClientPageScope

local ChartsSortDetailScopeFields = require(Charts.ChartsSortDetailPage.ChartsSortDetailScopeFields)

local function canStartGenreRefresh(configKey: string): boolean -- 1 equivalent call inferred from this helper
	return not getSduiApiStore().isInFlight(configKey)
end

local function finishRefresh(configKey: string, flag: boolean) -- 2 equivalent calls inferred from this helper
	local sduiClientPageScope = getSduiClientPageScope(configKey)
	if flag then
		local result = sduiClientPageScope.get(ChartsSortDetailScopeFields.DesiredGenre)
		sduiClientPageScope.set(ChartsSortDetailScopeFields.SafeGenre, result)
	else
		local result = sduiClientPageScope.get(ChartsSortDetailScopeFields.SafeGenre)
		sduiClientPageScope.set(ChartsSortDetailScopeFields.DesiredGenre, result)
	end
end

local function settleGenreRefresh(configKey: string, p)
	local isTable = typeof(p) == "table"
	if not isTable then
		return Promise.reject("ChartsSortDetail genre refresh non-table result")
	end

	finishRefresh(configKey, true) -- inferred equivalent call

	return Promise.resolve(p)
end

local function refreshChartsSortDetailGenre(data)
	local configKey = data.configKey
	local selectedGenre = data.selectedGenre

	if typeof(configKey) ~= "string" or configKey == "" then
		return nil
	end
	if typeof(selectedGenre) ~= "string" or selectedGenre == "" then
		return nil
	elseif not canStartGenreRefresh(configKey) then -- inferred equivalent call
		return nil
	end

	local sduiClientPageScope = getSduiClientPageScope(configKey)
	sduiClientPageScope.set(ChartsSortDetailScopeFields.DesiredGenre, selectedGenre)

	return getSduiApiStore().refreshFromApi({
		configKey = configKey,
		loadTimer = data.loadTimer,
	}):andThen(function(p)
		return settleGenreRefresh(configKey, p)
	end)
		:catch(function(err)
			finishRefresh(configKey, false) -- inferred equivalent call
			return Promise.reject(err)
		end)
end

return refreshChartsSortDetailGenre