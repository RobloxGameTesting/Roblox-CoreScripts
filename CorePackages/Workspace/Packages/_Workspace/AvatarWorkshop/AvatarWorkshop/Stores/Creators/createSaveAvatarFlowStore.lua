local AvatarWorkshop = script:FindFirstAncestor("AvatarWorkshop")
local parent = AvatarWorkshop.Parent

local Signals = require(parent.Signals)
local createSignal = Signals.createSignal

local AvatarStateTypes = require(AvatarWorkshop.Stores.AvatarStateTypes)
local SaveAvatarFlowStepEnum = require(AvatarWorkshop.Enums.SaveAvatarFlowStepEnum)
local SaveOutfitFailureEnum = require(AvatarWorkshop.Enums.SaveOutfitFailureEnum)
local FFlagAXAvatarWorkshopPinning = require(AvatarWorkshop.Flags.FFlagAXAvatarWorkshopPinning)
local createWornOutfitStore = require(AvatarWorkshop.Stores.Creators.createWornOutfitStore)
local createOutfitSaverStore = require(AvatarWorkshop.Stores.Creators.createOutfitSaverStore)

local function createSaveAvatarFlowStore(p)
	local signal, fn = createSignal(nil)

	local signal2, fn2 = createSignal(nil)

	local signal3, fn3 = createSignal(nil)

	local signal4, fn4 = createSignal(nil)
	local signal5, fn5 = createSignal(false)

	local signal6, fn6 = createSignal(nil)

	local v
	local v2 = ""
	local v3 = true
	local onSaved
	local flag = false

	local count = 0

	local function close() -- 4 equivalent calls inferred from this helper
		count += 1
		v = nil
		v2 = ""
		v3 = true
		onSaved = nil
		flag = false
		fn(nil)
		fn2(nil)
		fn3(nil)
		fn4(nil)
		fn5(false)
	end

	local function canRetry(failure) -- 1 equivalent call inferred from this helper
		if failure == SaveOutfitFailureEnum.InvalidName then
			return v3
		end

		return failure == SaveOutfitFailureEnum.SaveInProgress
	end

	local function showDuplicateNoticeIfWorn(): boolean -- 2 equivalent calls inferred from this helper
		if flag then
			return false
		end

		local wornOutfit = p.wornOutfitStore.getWornOutfit(false)
		if wornOutfit == nil then
			return false
		end
		fn2(wornOutfit.itemName or "")
		fn(SaveAvatarFlowStepEnum.DuplicateNotice)
		return true
	end

	local function save()
		local v4 = v
		if v4 == nil then
			return
		end
		local thisCount = count
		fn4(nil)
		fn5(false)
		fn(SaveAvatarFlowStepEnum.Saving)

		p.outfitSaverStore.saveAvatarAsOutfit(v4, v2)
			:andThen(function(data)
				if count ~= thisCount then
					return
				end
				if data.success then
					local onSaved2 = onSaved
					local name = v2
					close() -- inferred equivalent call

					if not FFlagAXAvatarWorkshopPinning or onSaved2 == nil or data.outfitId ~= nil then
						fn6({ name = name })
					end
					if onSaved2 then
						if FFlagAXAvatarWorkshopPinning then
							onSaved2(data.outfitId)
						else
							onSaved2()
						end
					end
				else
					local failure = data.failure or SaveOutfitFailureEnum.Other
					fn4(failure)
					fn5(canRetry(failure)) -- inferred equivalent call
					fn(SaveAvatarFlowStepEnum.SaveFailed)
				end
			end)
			:catch(
				function(err)
					if count ~= thisCount then
						return
					end
					warn("createSaveAvatarFlowStore: saving the avatar failed:", err)
					fn4(SaveOutfitFailureEnum.Other)
					fn5(false)
					fn(SaveAvatarFlowStepEnum.SaveFailed)
				end
			)
	end

	local function start(p)
		local result = signal(false)
		if result ~= nil and result ~= SaveAvatarFlowStepEnum.SaveFailed then
			return
		end
		close() -- inferred equivalent call
		fn6(nil)
		onSaved = if p then p.onSaved else nil
		if not showDuplicateNoticeIfWorn() then -- inferred equivalent call
			fn(SaveAvatarFlowStepEnum.AddAvatar)
		end
	end

	local function confirmDuplicate()
		if signal(false) == SaveAvatarFlowStepEnum.DuplicateNotice then
			flag = true
			fn(SaveAvatarFlowStepEnum.AddAvatar)
		end
	end

	local function confirmAvatar(p, flag: boolean)
		if signal(false) ~= SaveAvatarFlowStepEnum.AddAvatar then
			return
		elseif showDuplicateNoticeIfWorn() then -- inferred equivalent call
			return
		end
		v = p
		v3 = flag
		if v3 then
			fn(SaveAvatarFlowStepEnum.NameAvatar)
		else
			v2 = ""
			save()
		end
	end

	local function confirmName(p: string)
		if signal(false) ~= SaveAvatarFlowStepEnum.NameAvatar then
			return
		end
		v2 = p
		save()
	end

	local function retry()
		if signal(false) ~= SaveAvatarFlowStepEnum.SaveFailed or not signal5(false) then
			return
		end

		if signal4(false) == SaveOutfitFailureEnum.InvalidName then
			fn4(nil)
			fn5(false)
			fn3(v2)
			fn(SaveAvatarFlowStepEnum.NameAvatar)
		else
			save()
		end
	end

	local function cancel()
		if signal(false) ~= nil then
			close() -- inferred equivalent call
		end
	end

	local function dismissAddedAvatar()
		fn6(nil)
	end

	local function dismissFailure()
		if signal(false) == SaveAvatarFlowStepEnum.SaveFailed then
			close() -- inferred equivalent call
		end
	end

	return {
		getStep = signal,
		getDuplicateOutfitName = signal2,
		getDefaultName = signal3,
		getSaveFailure = signal4,
		getCanRetry = signal5,
		getAddedAvatar = signal6,
		dismissAddedAvatar = dismissAddedAvatar,
		start = start,
		confirmDuplicate = confirmDuplicate,
		confirmAvatar = confirmAvatar,
		confirmName = confirmName,
		retry = retry,
		cancel = cancel,
		dismissFailure = dismissFailure,
	}
end

return createSaveAvatarFlowStore