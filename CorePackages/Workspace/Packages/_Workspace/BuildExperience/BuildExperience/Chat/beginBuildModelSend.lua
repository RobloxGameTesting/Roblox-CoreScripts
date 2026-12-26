local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local CreatorAgentChat = require(parent.DataHydration.CreatorAgentChat)
local FFlagBuildExperienceAdvancedPreviewSpecs = require(parent.SharedFlags).FFlagBuildExperienceAdvancedPreviewSpecs
local CreatorCredit = require(parent.DataHydration.CreatorCredit)
local createBuildModelSelectionStore = require(BuildExperience.Stores.GetBuildModelSelectionStore.createBuildModelSelectionStore)
local chatConstants = require(script.Parent.chatConstants)
local FFlagBuildExperiencePaywallBlockTelemetry = require(BuildExperience.Flags.FFlagBuildExperiencePaywallBlockTelemetry)

local function withModelTier(blockDetails, tier) -- 1 equivalent call inferred from this helper
	return {
		modelTier = if blockDetails ~= nil and blockDetails.modelTier ~= nil then blockDetails.modelTier else tier,
		requiredRobux = if blockDetails ~= nil then blockDetails.requiredRobux else nil,
		availableRobux = if blockDetails ~= nil then blockDetails.availableRobux else nil,
	}
end

local function isAvailable(models, tier): boolean -- 2 equivalent calls inferred from this helper
	if models == nil then
		return tier == "default"
	end
	for _, v in models.available do
		if v.id == tier then
			return true
		end
	end
	return false
end

local function awaitRefreshedQuota(p, tier, callback)
	local getTierQuotaSummarySignals = p.getTierQuotaSummarySignals
	local refreshTierQuotaSummary = p.refreshTierQuotaSummary
	if getTierQuotaSummarySignals == nil or refreshTierQuotaSummary == nil then
		return nil
	end
	local data = getTierQuotaSummarySignals("PRODUCT_BUILD", tier).data(false)
	local result = refreshTierQuotaSummary("PRODUCT_BUILD", tier)
	local endTime = os.clock() + chatConstants.CAS_RPC_TIMEOUT_SECONDS
	while callback() and os.clock() < endTime do
		local status = result.status(false)
		if status == "Failed" then
			return nil
		end
		local data2 = result.data(false)
		if status == "Ready" and data2 ~= nil and data2 ~= data then
			return data2
		end
		task.wait()
	end
	return nil
end

local function beginBuildModelSend(data, p, p2, p3)
	if data == nil then
		return nil
	end
	local lock = data.acquireLock()
	if lock == nil then
		return nil
	end
	local isSelected = p3 ~= nil and p3.isSelected

	local text = FFlagBuildExperienceAdvancedPreviewSpecs
		and p3 ~= nil
		and p3.previewSpecName == "build-on-mobile-advanced"
		and "advanced"
		or "default"

	local sendConfiguration = CreatorAgentChat.captureSendConfiguration(
		if isSelected then text else assert(data.getSelection(false)).intendedTier,
		p2
	)
	local flag = false
	local flag2 = false
	local v
	local currentSessionId
	local function isCurrent(): boolean -- 4 equivalent calls inferred from this helper
		return not flag and data.getSelection(false) ~= nil and (v == nil or v.getCasSessionId() == currentSessionId)
	end
	local function release() -- 1 equivalent call inferred from this helper
		if not flag then
			flag = true
			data.releaseLock(lock)
		end
	end
	local function unlockSelection()
		data.releaseLock(lock)
	end
	local function prepare(data2)
		assert(not flag2, "A model send attempt can only prepare once")
		flag2 = true
		if not isCurrent() then -- inferred equivalent call
			return nil, nil
		end
		local flag = data2.getCasSessionId() == nil
		if flag then
			data.restoreTier(sendConfiguration.tier)
		end
		local sessionId, setupError = data2.prepareSession({
			sendConfiguration = sendConfiguration,
			isCancelled = function(): boolean
				return not isCurrent() -- inferred equivalent call
			end,
		})

		if not isCurrent() then -- inferred equivalent call
			return nil, nil
		end

		if sessionId == nil and setupError == nil then
			release() -- inferred equivalent call

			return nil, nil
		end
		if sessionId == nil or data2.getCasSessionId() ~= sessionId then
			return nil, {
				kind = "setup",
				errorCode = if setupError ~= nil then setupError.errorCode else nil,
				reason = if setupError ~= nil then setupError.fundingReason else nil,
				setupError = setupError,
				blockDetails = if FFlagBuildExperiencePaywallBlockTelemetry and setupError ~= nil and setupError.fundingReason ~= nil and setupError.fundingDetails == nil
					then withModelTier(nil, sendConfiguration.tier) -- inferred equivalent call
					else nil,
			}
		end

		v = data2
		currentSessionId = sessionId
		local models = data2.getModels(false)
		if not flag and models ~= nil then
			data.restoreTier(models.current)
		end
		local tier
		if flag or isSelected == true then
			tier = sendConfiguration.tier
		else
			tier = assert(data.getSelection(false)).intendedTier
		end
		data.restoreTier(tier)
		if not isAvailable(models, tier) then -- inferred equivalent call
			return nil, { kind = "unavailable" }
		end
		local v2 = table.freeze({
			tier = tier,
			experiment = sendConfiguration.experiment,
			sessionId = sessionId,
			universeId = data2.universeId,
			placeId = data2.placeId,
		})
		local data3 = awaitRefreshedQuota(p, v2.tier, isCurrent)
		if not isCurrent() then -- inferred equivalent call
			return nil, nil
		end

		if data3 == nil or data3.allowed == nil then
			return nil, { kind = "quota" }
		end
		if not data3.allowed then
			return nil, {
				kind = "denied",
				errorCode = CreatorAgentChat.ErrorCodes.OutOfCredits,
				reason = data3.reason,
				blockDetails = if FFlagBuildExperiencePaywallBlockTelemetry
					then withModelTier(data3.blockDetails, v2.tier)
					else nil,
			}
		end

		if not isAvailable(data2.getModels(false), v2.tier) then -- inferred equivalent call
			return nil, { kind = "unavailable" }
		end
		return v2, nil
	end
	return { prepare = prepare, isCurrent = isCurrent, release = release, unlockSelection = unlockSelection }
end

return beginBuildModelSend