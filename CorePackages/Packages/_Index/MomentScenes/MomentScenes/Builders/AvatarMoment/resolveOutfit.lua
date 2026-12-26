local Players = game:GetService("Players")

local r15 = Enum.HumanoidRigType.R15

local function isKnownAvatarType(playerAvatarType: string?): boolean -- 1 equivalent call inferred from this helper
	return playerAvatarType == "R6" or playerAvatarType == "R15"
end

local function rigTypeFromName(playerAvatarType: string?) -- 2 equivalent calls inferred from this helper
	if not isKnownAvatarType(playerAvatarType) then -- inferred equivalent call
		warn(`resolveOutfit: unrecognized PlayerAvatarType {playerAvatarType}, assuming R15`)
	end
	if playerAvatarType == "R6" then
		return Enum.HumanoidRigType.R6
	end
	return r15
end

local function gearAssetIdFromAssets(assets)
	if typeof(assets) ~= "table" then
		return nil
	end
	for _, asset in assets do
		if typeof(asset) == "table" then
			local assetType = asset.AssetType or asset.assetType
			local id = if typeof(assetType) == "table" then assetType.Id or assetType.id else nil
			if id == Enum.AssetType.Gear.Value then
				local assetId = asset.Id or asset.id
				if typeof(assetId) == "number" and assetId > 0 then
					return assetId
				end
			end
		end
	end
	return nil
end

local function resolveDetails(p: number)
	local success, result = pcall(function()
		return game:GetService("AvatarEditorService"):GetOutfitDetailsAsync(p)
	end)
	if not success or typeof(result) ~= "table" then
		warn(`resolveOutfit: outfit {p} details unavailable, assuming R15 ({result})`)
		return {
			rigType = r15,
			gearAssetId = nil,
		}
	end
	return {
		rigType = rigTypeFromName(result.PlayerAvatarType), -- inferred equivalent call
		gearAssetId = gearAssetIdFromAssets(result.Assets),
	}
end

local function resolve(p: number)
	local success, result = pcall(function()
		return Players:GetHumanoidDescriptionFromOutfitIdAsync(p)
	end)
	if not success or typeof(result) ~= "Instance" then
		error(`resolveOutfit: outfit {p} did not resolve ({result})`)
	end

	local details = resolveDetails(p)
	return {
		rigType = details.rigType,
		humanoidDescription = result,
		gearAssetId = details.gearAssetId,
	}
end

local function resolveUserDetails(p: number)
	local success, result = pcall(function()
		return Players:GetCharacterAppearanceInfoAsync(p)
	end)
	if not success or typeof(result) ~= "table" then
		warn(`resolveOutfit: user {p} appearance info unavailable, assuming R15 ({result})`)
		return {
			rigType = r15,
			gearAssetId = nil,
		}
	end
	return {
		rigType = rigTypeFromName(result.playerAvatarType), -- inferred equivalent call
		gearAssetId = gearAssetIdFromAssets(result.assets),
	}
end

local function resolveUser(p: number)
	local success, result = pcall(function()
		return Players:GetHumanoidDescriptionFromUserIdAsync(p)
	end)
	if not success or typeof(result) ~= "Instance" then
		error(`resolveOutfit: user {p} did not resolve ({result})`)
	end

	local userDetails = resolveUserDetails(p)
	return {
		rigType = userDetails.rigType,
		humanoidDescription = result,
		gearAssetId = userDetails.gearAssetId,
	}
end

return {
	resolve = resolve,
	resolveUser = resolveUser,
	rigTypeFromName = rigTypeFromName,
	isKnownAvatarType = isKnownAvatarType,
	gearAssetIdFromAssets = gearAssetIdFromAssets,
}