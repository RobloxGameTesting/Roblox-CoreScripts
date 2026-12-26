local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local DataHydration = require(parent.DataHydration)
local CreatorAgentChat = require(parent.DataHydration.CreatorAgentChat)
local HttpClient = require(parent.HttpClient)
local Promise = require(parent.Promise)
local UniverseConfiguration = require(parent.DataHydration.UniverseConfiguration)
local UniverseSearch = require(parent.DataHydration.UniverseSearch)
local UniverseActivation = require(parent.DataHydration.UniverseActivation)
local UrlBuilder = require(parent.UrlBuilder).UrlBuilder
local GetBuildExperienceRefreshStore = require(BuildExperience.Stores.GetBuildExperienceRefreshStore)
local rehydrateGameMetadata = require(BuildExperience.utils.rehydrateGameMetadata)
local FFlagBuildExperienceActionOutcomeTelemetry = require(BuildExperience.Flags.FFlagBuildExperienceActionOutcomeTelemetry)

local defineFastInt = game:DefineFastInt("BuildExperienceSetAudiencesMaxRetries", 3)
local defineFastInt2 = game:DefineFastInt("BuildExperienceSetAudiencesRetryDelayMs", 3000)

local defineFastFlag = game:DefineFastFlag("BuildExperienceSecondActivateAfterSetAudiences", false)

local Debug = CreatorAgentChat.debug

local urlBuilder = UrlBuilder.fromString("create:dashboard/creations/experiences/{universeId}/configure")

local urlBuilder2 = UrlBuilder.fromString("create:dashboard/creations/experiences/{universeId}/experience-questionnaire")

local function getCreatorHubConfigureUrl(universeId: number)
	return urlBuilder({ universeId = universeId })
end

local function getCreatorHubAnalyticsUrl(universeId: number, p: string, rangeType: string?)
	local creatorHubAnalyticsUrl = UrlBuilder.fromString(`create:dashboard/creations/experiences/\{universeId}/{p}`)({
		universeId = universeId,
	})
	if rangeType ~= nil then
		creatorHubAnalyticsUrl = UrlBuilder.addQueryString(creatorHubAnalyticsUrl, { rangeType = rangeType })
	end
	return creatorHubAnalyticsUrl
end

local function getExperienceQuestionnaireUrl(universeId: number)
	return urlBuilder2({ universeId = universeId })
end

local function saveAndPublishPlace(p)
	Debug.log("info", "GameConfigurationActions save_and_publish started", { placeId = p.placeId })
	local sessionSaveAndPublish = CreatorAgentChat.getCreatorAgentChatStore().sessionSaveAndPublish(p)
	return HttpClient.asPromise(sessionSaveAndPublish)
end

local function archiveGame(universeId: number)
	Debug.log("info", "GameConfigurationActions archive started", { universeId = universeId })
	return UniverseConfiguration.getUniverseConfigurationStore().patchConfiguration(universeId, {
		isArchived = true,
	}):andThen(function()
		Debug.log("info", "GameConfigurationActions archive succeeded", { universeId = universeId })
		UniverseSearch.getUniverseSearchStore().invalidateAll()
		GetBuildExperienceRefreshStore().bumpRefreshTick()
	end)
		:catch(function(err)
			Debug.log("warn", "GameConfigurationActions archive failed", {
				error = tostring(err),
				universeId = universeId,
			})
			if FFlagBuildExperienceActionOutcomeTelemetry then
				return Promise.reject(err)
			end
		end)
end

local function updateTitleDescription(universeId: number, name: string, description: string)
	Debug.log("info", "GameConfigurationActions title and description update started", {
		universeId = universeId,
	})
	local universeConfigurationStore = UniverseConfiguration.getUniverseConfigurationStore()

	return universeConfigurationStore.patchConfiguration(universeId, {
		name = name,
		description = description,
	}):andThen(function(p)
		UniverseSearch.getUniverseSearchStore().updateSearchItem(universeId, {
			name = name,
			description = description,
		})
		local gameInfoStore = DataHydration.Game.getGameInfoStore(false)
		if gameInfoStore.updateGameInfo == nil then
			Debug.log("warn", "GameConfigurationActions updateGameInfo unavailable", {
				universeId = universeId,
				source = "updateTitleDescription",
			})
		else
			gameInfoStore.updateGameInfo(tostring(universeId), {
				name = name,
				description = description,
			})
		end
		return p
	end)
end

local function buildPublicAudiences(audiences)
	local publicAudiences = {}
	for _, audience in audiences do
		if audience ~= UniverseActivation.Audience.Public and audience ~= UniverseActivation.Audience.Friends then
			table.insert(publicAudiences, audience)
		end
	end
	table.insert(publicAudiences, UniverseActivation.Audience.Public)
	return publicAudiences
end

local function updateCachedAudience(universeId: number, audiences, isActive: boolean?)
	local privacyType = UniverseConfiguration.getPrivacyTypeForAudiences(audiences)
	local universeConfigurationStore = UniverseConfiguration.getUniverseConfigurationStore()
	universeConfigurationStore.updateConfiguration(universeId, {
		privacyType = privacyType,
		audiences = audiences,
	})
	universeConfigurationStore.updateSummary(universeId, {
		isActive = isActive,
		privacyType = privacyType,
		audiences = audiences,
	})
end

local function hasPublicAudience(audiences): boolean -- 1 equivalent call inferred from this helper
	return audiences ~= nil and table.find(audiences, UniverseActivation.Audience.Public) ~= nil
end

local function audienceFailure(p, publishResult)
	return {
		stage = "set_audience",
		errorMessage = if typeof(p) == "table" and p.errorMessage ~= nil then tostring(p.errorMessage) else tostring(p),
		publishResult = publishResult,
		cause = if FFlagBuildExperienceActionOutcomeTelemetry then p else nil,
	}
end

local function setAudiencesForPublish(universeActivationStore, universeId: number, audiences)
	local publicAudiences = buildPublicAudiences(audiences)
	return Promise.retryWithDelay(
		function()
			return universeActivationStore.setAudiences(universeId, publicAudiences)
		end,
		defineFastInt,
		defineFastInt2 / 1000
	):andThen(
		function(p)
			updateCachedAudience(universeId, p.audiences, true)
			if not hasPublicAudience(p.audiences) then -- inferred equivalent call
				Debug.log("warn", "GameConfigurationActions set audience missing Public", {
					universeId = universeId,
				})
				return Promise.reject({ errorMessage = "setAudiences did not return a Public audience" })
			end

			return p
		end
	)
end

local function publishExperience(data)
	local function publishPlace() -- 1 equivalent call inferred from this helper
		return saveAndPublishPlace({
			placeId = data.placeId,
			title = data.title,
			description = data.description,
		})
	end
	local promise

	if data.isActive then
		local universeActivationStore = UniverseActivation.getUniverseActivationStore()

		promise = publishPlace():andThen(function(publishResult) -- inferred equivalent call
			return setAudiencesForPublish(universeActivationStore, data.universeId, data.audiences):andThen(function()
				return publishResult
			end, function(err)
				return Promise.reject(audienceFailure(err, publishResult))
			end)
		end)
	else
		local universeActivationStore = UniverseActivation.getUniverseActivationStore()
		Debug.log("info", "GameConfigurationActions publish activate-and-set-audience started", {
			universeId = data.universeId,
			placeId = data.placeId,
		})
		local function setPublicAudience() -- 1 equivalent call inferred from this helper
			return setAudiencesForPublish(universeActivationStore, data.universeId, data.audiences):andThen(function()
				if defineFastFlag then
					return universeActivationStore.activate(data.universeId):catch(function(err)
						Debug.log("warn", "GameConfigurationActions second activate failed", {
							error = tostring(err),
							universeId = data.universeId,
						})
					end)
				end
				return nil
			end)
		end

		promise = universeActivationStore.activate(data.universeId)
			:andThen(function()
				return publishPlace()
			end)
			:andThen(function(publishResult)
				return setPublicAudience():andThen(function() -- inferred equivalent call
					return publishResult
				end, function(err)
					return Promise.reject(audienceFailure(err, publishResult))
				end)
			end)
	end

	return promise:finally(function()
		rehydrateGameMetadata(data.universeId)
		return promise
	end)
end

return {
	PublishFailureStage = { SetAudience = "set_audience" },
	getCreatorHubConfigureUrl = getCreatorHubConfigureUrl,
	getCreatorHubAnalyticsUrl = getCreatorHubAnalyticsUrl,
	publishExperience = publishExperience,
	getExperienceQuestionnaireUrl = getExperienceQuestionnaireUrl,
	saveAndPublishPlace = saveAndPublishPlace,
	archiveGame = archiveGame,
	updateCachedAudience = updateCachedAudience,
	updateTitleDescription = updateTitleDescription,
}