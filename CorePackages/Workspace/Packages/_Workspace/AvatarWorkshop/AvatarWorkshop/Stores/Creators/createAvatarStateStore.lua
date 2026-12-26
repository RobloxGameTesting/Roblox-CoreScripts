local AvatarWorkshop = script:FindFirstAncestor("AvatarWorkshop")
local parent = AvatarWorkshop.Parent

local Players = game:GetService("Players")

local AvatarInventory = require(parent.DataHydration.AvatarInventory)
local Signals = require(parent.Signals)
local createComputed = Signals.createComputed
local createSignal = Signals.createSignal

local AvatarAssetTypeMappings = require(AvatarWorkshop.Constants.AvatarAssetTypeMappings)
local AvatarStateTypes = require(AvatarWorkshop.Stores.AvatarStateTypes)
local BodyPartColors = require(AvatarWorkshop.Utils.BodyPartColors)
local HumanoidDescriptionAssets = require(AvatarWorkshop.Utils.HumanoidDescriptionAssets)
local createAvatarStateFromOutfitDetail = require(AvatarWorkshop.Utils.createAvatarStateFromOutfitDetail)
local equipOutfit = require(AvatarWorkshop.Utils.equipOutfit)
local getOutfitKind = require(AvatarWorkshop.Utils.getOutfitKind)
local isWearingOutfit = require(AvatarWorkshop.Utils.isWearingOutfit)
local saveAvatar = require(AvatarWorkshop.Utils.saveAvatar)
local FFlagAvatarWorkshopTelemetry = require(AvatarWorkshop.Flags.FFlagAvatarWorkshopTelemetry)
local Telemetry = require(AvatarWorkshop.Constants.Telemetry)
local sendCounter = if FFlagAvatarWorkshopTelemetry then require(AvatarWorkshop.Telemetry.sendCounter) else nil
local sendStat = if FFlagAvatarWorkshopTelemetry then require(AvatarWorkshop.Telemetry.sendStat) else nil

local assetTypeFromId = AvatarAssetTypeMappings.assetTypeFromId

local function createAvatarStateStore()
	local signal, fn = createSignal(nil)

	local computed = createComputed(function(p)
		local result = signal(p)
		return if result then result.humanoidDescription else nil
	end)

	local function editDescription(callback)
		local result = signal(false)
		if result == nil then
			return
		end
		local humanoidDescriptionClone = result.humanoidDescription:Clone()
		if not callback(humanoidDescriptionClone) then
			return
		end
		fn(table.freeze({
			humanoidDescription = humanoidDescriptionClone,
			rigType = result.rigType,
			gearId = result.gearId,
		}))
	end

	local signal2, fn2 = createSignal(nil)

	local function load(avatarStateFromOutfitDetail)
		fn(table.freeze({
			humanoidDescription = avatarStateFromOutfitDetail.humanoidDescription:Clone(),
			rigType = avatarStateFromOutfitDetail.rigType,
			gearId = avatarStateFromOutfitDetail.gearId,
		}))
	end

	local debounce = false
	local signal3, fn3 = createSignal(false)

	local function loadCurrentAvatar()
		if debounce or signal(false) ~= nil then
			return
		end
		debounce = true
		fn3(false)
		AvatarInventory.fetchCurrentAvatar():andThen(function(p)
			debounce = false

			if signal(false) ~= nil then
				return
			end
			local avatarStateFromOutfitDetail = createAvatarStateFromOutfitDetail(p)

			HumanoidDescriptionAssets.setEquippedEmotes(avatarStateFromOutfitDetail.humanoidDescription, p.emotes)
			load(avatarStateFromOutfitDetail)
			fn2(signal(false))
		end, function(err)
			debounce = false
			fn3(true)

			if typeof(err) == "table" then
				warn("AvatarWorkshop: couldn't load the current avatar:", err.responseCode, err.errorMessage)
			else
				warn("AvatarWorkshop: couldn't load the current avatar:", err)
			end
		end)
	end

	local computed2 = createComputed(function(p)
		local result = signal(p)
		return if result then result.rigType else nil
	end)

	local function setRigType(rigType)
		local result = signal(false)
		if result == nil or result.rigType == rigType then
			return
		end
		fn(table.freeze({
			humanoidDescription = result.humanoidDescription,
			rigType = rigType,
			gearId = result.gearId,
		}))
	end

	local computed3 = createComputed(function(p)
		local result = signal(p)
		return if result then result.gearId else nil
	end)

	local function setGearId(gearId: number?)
		local result = signal(false)
		if result == nil or result.gearId == gearId then
			return
		end
		fn(table.freeze({
			humanoidDescription = result.humanoidDescription,
			rigType = result.rigType,
			gearId = gearId,
		}))
	end

	local function setBodyPartColors(items, bodyPartColors: Color3)
		editDescription(function(p)
			local v = false
			for _, item in items do
				v = BodyPartColors.setColor(p, item, bodyPartColors) or v
			end
			return v
		end)
	end

	local computed4 = createComputed(function(p)
		local result = {}
		local result2 = signal(p)
		if result2 then
			for _, equippedAssetId in HumanoidDescriptionAssets.getEquippedAssetIds(result2.humanoidDescription) do
				result[equippedAssetId] = true
			end
			if result2.gearId then
				result[result2.gearId] = true
			end
			for _, equippedEmote in HumanoidDescriptionAssets.getEquippedEmotes(result2.humanoidDescription) do
				result[equippedEmote] = true
			end
		end
		return result
	end)

	local function toggleAsset(key: number, avatarAssetType, list)
		local flag = computed4(false)[key] == true
		if avatarAssetType == Enum.AvatarAssetType.Gear then
			setGearId(if flag then nil else key)
		elseif flag then
			editDescription(function(p)
				return HumanoidDescriptionAssets.unequipAsset(p, key, avatarAssetType)
			end)
		else
			editDescription(function(p)
				if list and table.find(list, avatarAssetType) then
					local list2 = {}
					for _, item in list do
						if item ~= avatarAssetType then
							table.insert(list2, item)
						end
					end
					if #list2 > 0 then
						HumanoidDescriptionAssets.clearAssetTypes(p, list2)
					end
				end
				return HumanoidDescriptionAssets.equipAsset(p, key, avatarAssetType)
			end)
		end
	end

	local computed5 = createComputed(function(p)
		local result = signal(p)
		return if result then HumanoidDescriptionAssets.getEquippedEmotes(result.humanoidDescription) else {}
	end)

	local function equipEmote(a: number, b: number)
		editDescription(function(p)
			return HumanoidDescriptionAssets.setEmoteSlot(p, b, a)
		end)
	end

	local function unequipEmote(p: number)
		editDescription(function(p2)
			return HumanoidDescriptionAssets.clearEmoteSlot(p2, p)
		end)
	end

	local function takeOffOutfit(p)
		editDescription(function(p2)
			local flag = false
			for _, asset in p.assets do
				local entry = assetTypeFromId[asset.assetType.id]
				if entry and HumanoidDescriptionAssets.unequipAsset(p2, asset.id, entry) then
					flag = true
				end
			end
			return flag
		end)
		for _, asset in p.assets do
			if asset.assetType.id == Enum.AvatarAssetType.Gear.Value and computed3(false) == asset.id then
				setGearId(nil)
			end
		end
	end

	local function toggleOutfit(p, kind: string)
		local result = signal(false)

		if result == nil then
			loadCurrentAvatar()
			return
		end

		local wearingOutfit = (kind == "DynamicHead" or kind == "Shoes" or kind == "Animations")
			and isWearingOutfit(createAvatarStateFromOutfitDetail(p), kind, result)
		if wearingOutfit then
			takeOffOutfit(p)
		else
			fn(table.freeze(equipOutfit(result, p, kind)))
		end
	end

	local computed6 = createComputed(function(p)
		return signal(p) ~= signal2(p)
	end)

	local signal4, fn4 = createSignal(false)

	local localPlayer = Players.LocalPlayer
	if localPlayer then
		localPlayer.CharacterAdded:Connect(function()
			fn4(false)
		end)
	end

	local function getDroppedAssetIds(humanoidDescription, p)
		local equippedAssetIdSet = {}
		for _, equippedAssetId in HumanoidDescriptionAssets.getEquippedAssetIds(p) do
			equippedAssetIdSet[equippedAssetId] = true
		end

		local equippedAssetIdSet2 = {}
		local flag = false
		for _, equippedAssetId in HumanoidDescriptionAssets.getEquippedAssetIds(humanoidDescription) do
			if not equippedAssetIdSet[equippedAssetId] then
				equippedAssetIdSet2[equippedAssetId] = true
				flag = true
			end
		end
		return if flag then equippedAssetIdSet2 else nil
	end

	local function save(): boolean
		local result = signal(false)
		if result == nil then
			return false
		end

		if result == signal2(false) then
			if FFlagAvatarWorkshopTelemetry then
				sendCounter(Telemetry.Counters.SaveAvatar, { status = Telemetry.Status.Unchanged })
			end
			return true
		end
		if FFlagAvatarWorkshopTelemetry then
			sendCounter(Telemetry.Counters.SaveAvatar, { status = Telemetry.Status.Request })
		end
		local now = if FFlagAvatarWorkshopTelemetry then os.clock() else nil
		local success, v, message = saveAvatar(result)
		if FFlagAvatarWorkshopTelemetry and now then
			sendStat(Telemetry.Stats.SaveAvatarLatency, (os.clock() - now) * 1000)
		end
		if not success then
			if FFlagAvatarWorkshopTelemetry then
				sendCounter(Telemetry.Counters.SaveAvatar, {
					status = Telemetry.Status.Error,
					message = message or "Error",
				})
			end
			return false
		end

		local v2 = result

		local droppedAssetIds = if v then getDroppedAssetIds(result.humanoidDescription, v) else nil

		if droppedAssetIds then
			local humanoidDescriptionClone = result.humanoidDescription:Clone()
			if HumanoidDescriptionAssets.unequipAssetIds(humanoidDescriptionClone, droppedAssetIds) then
				v2 = table.freeze({
					humanoidDescription = humanoidDescriptionClone,
					rigType = result.rigType,
					gearId = result.gearId,
				})
			end
			if signal(false) == result then
				fn(v2)
			else
				editDescription(function(p)
					return HumanoidDescriptionAssets.unequipAssetIds(p, droppedAssetIds)
				end)
			end
		end

		if FFlagAvatarWorkshopTelemetry then
			sendCounter(Telemetry.Counters.SaveAvatar, {
				status = Telemetry.Status.Success,
				droppedAssets = droppedAssetIds and "true" or "false",
			})
		end

		fn2(v2)
		fn4(true)
		return true
	end

	return {
		getAvatarState = signal,
		getHumanoidDescription = computed,
		getRigType = computed2,
		getGearId = computed3,
		getLoadCurrentAvatarFailed = signal3,
		getEquippedAssetIds = computed4,
		getEquippedEmotes = computed5,
		getHasChanges = computed6,
		getHasPendingAvatar = signal4,
		load = load,
		toggleOutfit = toggleOutfit,
		loadCurrentAvatar = loadCurrentAvatar,
		setRigType = setRigType,
		setGearId = setGearId,
		setBodyPartColors = setBodyPartColors,
		toggleAsset = toggleAsset,
		equipEmote = equipEmote,
		unequipEmote = unequipEmote,
		save = save,
	}
end

return createAvatarStateStore