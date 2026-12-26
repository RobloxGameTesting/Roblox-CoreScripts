local AvatarWorkshop = script:FindFirstAncestor("AvatarWorkshop")
local parent = AvatarWorkshop.Parent

local HttpClient = require(parent.HttpClient)
local Promise = require(parent.Promise)
local Signals = require(parent.Signals)
local createSignal = Signals.createSignal

local SaveOutfitFailureEnum = require(AvatarWorkshop.Enums.SaveOutfitFailureEnum)
local AvatarStateTypes = require(AvatarWorkshop.Stores.AvatarStateTypes)
local createOutfitRequestFromAvatarState = require(AvatarWorkshop.Utils.createOutfitRequestFromAvatarState)
local postCreateOutfit = require(AvatarWorkshop.WebApi.postCreateOutfit)

local function failed(failure)
	return table.freeze({ success = false, failure = failure })
end

local function toFailure(data) -- 1 equivalent call inferred from this helper
	local statusCode = if data.response then data.response.statusCode else nil
	if statusCode == 403 and data.responseCode == 1 then
		return SaveOutfitFailureEnum.OutfitLimitReached
	elseif statusCode == 400 and data.responseCode == 4 then
		return SaveOutfitFailureEnum.InvalidName
	elseif statusCode == 401 then
		return SaveOutfitFailureEnum.PermissionDenied
	end
	return SaveOutfitFailureEnum.Other
end

local function createOutfitSaverStore(options)
	local options2 = options or {}

	local signal, fn = createSignal(false)
	local currentPromise
	local v
	local v2

	local function isInFlightRequest(data, p: string): boolean -- 1 equivalent call inferred from this helper
		local v3 = v
		return v3 ~= nil
			and p == v2
			and data.humanoidDescription == v3.humanoidDescription
			and data.rigType == v3.rigType
			and data.gearId == v3.gearId
	end

	local function createOutfit(data, p: string)
		local scale
		return Promise.try(function()
			local outfitRequestFromAvatarState = createOutfitRequestFromAvatarState(data, p)
			scale = outfitRequestFromAvatarState.outfitDefinition.updateOutfitModel.scale
			return postCreateOutfit(outfitRequestFromAvatarState, options2.network)
		end)
			:andThen(function(outfitId: number?)
				return table.freeze({ success = true, outfitId = outfitId })
			end)
			:catch(function(data)
				if typeof(data) ~= "table" then
					warn("AvatarWorkshop: couldn't save the avatar as an outfit:", data)
					return failed(SaveOutfitFailureEnum.Other)
				end
				local failure = toFailure(data) -- inferred equivalent call
				if failure == SaveOutfitFailureEnum.Other then
					local statusCode = if data.response then data.response.statusCode else nil
					if statusCode == 400 and data.responseCode == 13 and scale then
						warn(
							"AvatarWorkshop: couldn't save the avatar as an outfit:",
							data.errorMessage or tostring(data),
							"scale sent:",
							game:GetService("HttpService"):JSONEncode(scale)
						)
					else
						warn(
							"AvatarWorkshop: couldn't save the avatar as an outfit:",
							data.errorMessage or tostring(data)
						)
					end
				end
				return failed(failure)
			end)
	end

	local function handleFor(promise)
		return promise:andThen(function(p)
			return p
		end)
	end

	local function saveAvatarAsOutfit(data, p: string)
		if currentPromise then
			if isInFlightRequest(data, p) then -- inferred equivalent call
				return handleFor(currentPromise)
			end
			return Promise.resolve(failed(SaveOutfitFailureEnum.SaveInProgress))
		end

		fn(true)
		local done = false

		local function finish() -- 1 equivalent call inferred from this helper
			if done then
				return
			end
			done = true
			currentPromise = nil
			v = nil
			v2 = nil
			fn(false)
		end

		local promise = createOutfit(data, p):andThen(function(p)
			finish() -- inferred equivalent call
			if p.success and options2.onOutfitCreated then
				xpcall(options2.onOutfitCreated, function(err)
					warn("AvatarWorkshop: saved the avatar as an outfit, but onOutfitCreated failed:", err)
				end, p.outfitId)
			end
			return p
		end)

		if not done then
			currentPromise = promise

			v = {
				humanoidDescription = data.humanoidDescription,
				rigType = data.rigType,
				gearId = data.gearId,
			}
			v2 = p
		end

		promise:finally(finish)
		return handleFor(promise)
	end

	return {
		getIsSaving = signal,
		saveAvatarAsOutfit = saveAvatarAsOutfit,
	}
end

return createOutfitSaverStore