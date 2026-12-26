local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local Promise = require(parent.Promise)
local MomentsCommon = require(parent.MomentsCommon)
local isStudio = require(parent.MomentsCommon.isStudio)
local GetFFlagEnableMomentTextGeneration = MomentsCommon.Flags.GetFFlagEnableMomentTextGeneration
local GetFFlagMomentTextGenerationDisableCache = require(Moments.Flags.GetFFlagMomentTextGenerationDisableCache)
local FFlagMomentTextGenerationFilteredSignal = MomentsCommon.Flags.FFlagMomentTextGenerationFilteredSignal

local dict = {}

local function log(formatString: string, ...)
	if _G.__MOMENTS_DISABLE_GEN_TEXT_LOG__ then
		return
	end
	print(`[moments-gen] {string.format(formatString, ...)}`)
end

local function mockResult() -- 2 equivalent calls inferred from this helper
	return {
		summary = "insane save",
		description = "no way i pulled this off — clutch save on the last second, everyone was screaming lol",
		error = nil,
	}
end

local function captureKey(p): string
	local localId
	pcall(function()
		localId = p.LocalId
	end)
	if localId ~= nil then
		return `local:{localId}`
	end
	if typeof(p) == "table" and p.assetId ~= nil then
		return `asset:{p.assetId}`
	end
	return `capture:{tostring(p)}`
end

local function resultName(result) -- 2 equivalent calls inferred from this helper
	if result == nil then
		return nil
	end
	local success, result2 = pcall(function()
		return result.Name
	end)
	if success and typeof(result2) == "string" then
		return result2
	end
	return nil
end

local function runGeneration(p, p2: string, p3: string?, options) -- 1 equivalent call inferred from this helper
	local captureService = options.captureService or game:GetService("CaptureService")
	local pollIntervalSeconds = options.pollIntervalSeconds or 1
	local maxPollAttempts = options.maxPollAttempts or 30

	return Promise.new(function(resolve, _, onCancel)
		local thread = task.spawn(function()
			local success, result, generationToken = pcall(function()
				if p3 ~= nil then
					return captureService:GenerateMomentTextAsync(p, p3)
				end
				return captureService:GenerateMomentTextAsync(p)
			end)

			if
				not success
				or resultName(result) ~= "Success" -- inferred equivalent call
				or typeof(generationToken) ~= "string"
				or #generationToken == 0
			then
				if not success then
					log("generation start failed for %s", p2)
				end

				if isStudio() then
					resolve(mockResult()) -- inferred equivalent call
				else
					resolve({ error = "REQUEST_FAILED" })
				end
				return
			end

			log("generation started for %s", p2)

			for _ = 1, maxPollAttempts do
				task.wait(pollIntervalSeconds)

				local success2, result2, summary, description = pcall(function()
					return captureService:CheckMomentTextStatusAsync(generationToken)
				end)

				if success2 then
					local result3 = resultName(result2) -- inferred equivalent call
					if result3 == "Success" then
						log("generation succeeded for %s", p2)
						resolve(
							{ summary = summary, description = description, generationToken = generationToken }
						)
						return
					elseif FFlagMomentTextGenerationFilteredSignal and result3 == "Filtered" then
						resolve({ error = "CONTENT_FILTERED" })
						return
					elseif result3 == "Failed" then
						resolve({ error = "GENERATION_FAILED" })
						return
					end
				end
			end

			resolve({ error = "TIMEOUT" })
		end)

		if GetFFlagEnableMomentTextGeneration() then
			onCancel(function()
				log("generation cancelled for %s", p2)
				task.cancel(thread)
			end)
		end
	end)
end

local function generateMomentText(p, kind: string?, options)
	local options2 = options or {}
	local isEngineEnabled = options2.isEngineEnabled or function()
		return game:GetEngineFeature("CaptureServiceGenerateMomentText")
	end

	if not isEngineEnabled() then
		if isStudio() then
			return Promise.resolve(mockResult()) -- inferred equivalent call
		end
		return Promise.resolve({ error = "ENGINE_UNSUPPORTED" })
	end
	local result = captureKey(p)

	if kind ~= nil and kind ~= "" then
		result = `{result}|tone:{kind}`
	end

	if GetFFlagMomentTextGenerationDisableCache() then
		return runGeneration(p, result, kind, options2)
	end

	if dict[result] ~= nil then
		return dict[result]
	end

	local result2 = runGeneration(p, result, kind, options2) -- inferred equivalent call
	dict[result] = result2

	result2:andThen(function(p)
		if p == nil or p.error ~= nil then
			dict[result] = nil
		end
	end, function()
		dict[result] = nil
	end)

	if GetFFlagEnableMomentTextGeneration() then
		result2:finally(function(p)
			if p == Promise.Status.Cancelled then
				dict[result] = nil
			end
		end)
	end

	return result2
end

return generateMomentText