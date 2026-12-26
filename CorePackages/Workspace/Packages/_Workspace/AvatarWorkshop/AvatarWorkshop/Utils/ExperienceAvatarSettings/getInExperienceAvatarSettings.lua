local AvatarWorkshop = script:FindFirstAncestor("AvatarWorkshop")

local AvatarSettingsEngineFeatures = require(AvatarWorkshop.Utils.ExperienceAvatarSettings.AvatarSettingsEngineFeatures)
local ExperienceAvatarSettingsTypes = require(AvatarWorkshop.Utils.ExperienceAvatarSettings.ExperienceAvatarSettingsTypes)

local classNameSet = {
	AvatarBodyRules = true,
	AvatarAnimationRules = true,
	AvatarCollisionRules = true,
	AvatarAccessoryRules = true,
	AvatarClothingRules = true,
	AvatarAbilityRules = true,
}

local function readBodyOverrides(subRules)
	return {
		[Enum.AvatarAssetType.Head] = subRules.HeadOverride,
		[Enum.AvatarAssetType.Torso] = subRules.TorsoOverride,
		[Enum.AvatarAssetType.LeftArm] = subRules.LeftArmOverride,
		[Enum.AvatarAssetType.RightArm] = subRules.RightArmOverride,
		[Enum.AvatarAssetType.LeftLeg] = subRules.LeftLegOverride,
		[Enum.AvatarAssetType.RightLeg] = subRules.RightLegOverride,
	}
end

local function readAccessoryOverrides(subRules)
	return {
		[Enum.AvatarAssetType.Hat] = subRules.HeadAccessoryOverride,
		[Enum.AvatarAssetType.HairAccessory] = subRules.HairAccessoryOverride,
		[Enum.AvatarAssetType.FaceAccessory] = subRules.FaceAccessoryOverride,
		[Enum.AvatarAssetType.NeckAccessory] = subRules.NeckAccessoryOverride,
		[Enum.AvatarAssetType.ShoulderAccessory] = subRules.ShoulderAccessoryOverride,
		[Enum.AvatarAssetType.FrontAccessory] = subRules.FrontAccessoryOverride,
		[Enum.AvatarAssetType.BackAccessory] = subRules.BackAccessoryOverride,
		[Enum.AvatarAssetType.WaistAccessory] = subRules.WaistAccessoryOverride,
	}
end

local function readClothingOverrides(subRules)
	return {
		[Enum.AvatarAssetType.TShirtAccessory] = subRules.TShirtAccessoryOverride,
		[Enum.AvatarAssetType.ShirtAccessory] = subRules.ShirtAccessoryOverride,
		[Enum.AvatarAssetType.JacketAccessory] = subRules.JacketAccessoryOverride,
		[Enum.AvatarAssetType.SweaterAccessory] = subRules.SweaterAccessoryOverride,
		[Enum.AvatarAssetType.PantsAccessory] = subRules.PantsAccessoryOverride,
		[Enum.AvatarAssetType.ShortsAccessory] = subRules.ShortsAccessoryOverride,
		[Enum.AvatarAssetType.DressSkirtAccessory] = subRules.DressSkirtAccessoryOverride,
	}
end

local function readRenamedClothingOverrides(subRules)
	return {
		[Enum.AvatarAssetType.LeftShoeAccessory] = subRules.LeftShoeAccessoryOverride,
		[Enum.AvatarAssetType.RightShoeAccessory] = subRules.RightShoeAccessoryOverride,
		[Enum.AvatarAssetType.Shirt] = subRules.ClassicShirtOverride,
		[Enum.AvatarAssetType.TShirt] = subRules.ClassicTShirtOverride,
		[Enum.AvatarAssetType.Pants] = subRules.ClassicPantsOverride,
	}
end

local list = {
	{
		className = "AvatarBodyRules",
		modeProperty = "AppearanceMode",
		slots = {
			{ assetType = Enum.AvatarAssetType.Head, property = "CustomHead" },
			{ assetType = Enum.AvatarAssetType.Torso, property = "CustomTorso" },
			{ assetType = Enum.AvatarAssetType.LeftArm, property = "CustomLeftArm" },
			{ assetType = Enum.AvatarAssetType.RightArm, property = "CustomRightArm" },
			{ assetType = Enum.AvatarAssetType.LeftLeg, property = "CustomLeftLeg" },
			{ assetType = Enum.AvatarAssetType.RightLeg, property = "CustomRightLeg" },
		},
	},
	{
		className = "AvatarAccessoryRules",
		modeProperty = "CustomAccessoryMode",
		slots = {
			{ assetType = Enum.AvatarAssetType.Hat, property = "CustomHeadAccessory" },
			{ assetType = Enum.AvatarAssetType.HairAccessory, property = "CustomHairAccessory" },
			{ assetType = Enum.AvatarAssetType.FaceAccessory, property = "CustomFaceAccessory" },
			{ assetType = Enum.AvatarAssetType.NeckAccessory, property = "CustomNeckAccessory" },
			{ assetType = Enum.AvatarAssetType.ShoulderAccessory, property = "CustomShoulderAccessory" },
			{ assetType = Enum.AvatarAssetType.FrontAccessory, property = "CustomFrontAccessory" },
			{ assetType = Enum.AvatarAssetType.BackAccessory, property = "CustomBackAccessory" },
			{ assetType = Enum.AvatarAssetType.WaistAccessory, property = "CustomWaistAccessory" },
		},
	},
	{
		className = "AvatarClothingRules",
		modeProperty = "CustomClothingMode",
		slots = {
			{ assetType = Enum.AvatarAssetType.TShirtAccessory, property = "CustomTShirtAccessory" },
			{ assetType = Enum.AvatarAssetType.ShirtAccessory, property = "CustomShirtAccessory" },
			{ assetType = Enum.AvatarAssetType.PantsAccessory, property = "CustomPantsAccessory" },
			{ assetType = Enum.AvatarAssetType.ShortsAccessory, property = "CustomShortsAccessory" },
			{ assetType = Enum.AvatarAssetType.DressSkirtAccessory, property = "CustomDressSkirtAccessory" },
			{ assetType = Enum.AvatarAssetType.JacketAccessory, property = "CustomJacketAccessory" },
			{ assetType = Enum.AvatarAssetType.SweaterAccessory, property = "CustomSweaterAccessory" },
			{ assetType = Enum.AvatarAssetType.LeftShoeAccessory, property = "CustomLeftShoesAccessory" },
			{ assetType = Enum.AvatarAssetType.RightShoeAccessory, property = "CustomRightShoesAccessory" },
			{ assetType = Enum.AvatarAssetType.Shirt, property = "CustomClassicShirtsAccessory" },
			{ assetType = Enum.AvatarAssetType.TShirt, property = "CustomClassicTShirtsAccessory" },
			{ assetType = Enum.AvatarAssetType.Pants, property = "CustomClassicPantsAccessory" },
		},
	},
}

local function asAvatarRules(avatarRules) -- 2 equivalent calls inferred from this helper
	return if avatarRules and avatarRules:IsA("AvatarRules") then avatarRules else nil
end

local function isWellFormed(avatarRules): boolean
	local classNameSet2 = {}
	for _, child in avatarRules:GetChildren() do
		local className = child.ClassName
		if not classNameSet[className] or classNameSet2[className] or #child:GetChildren() > 0 then
			return false
		end
		classNameSet2[className] = true
	end
	return true
end

local function tryRead(callback) -- 15 equivalent calls inferred from this helper
	local success, result = pcall(callback)
	return if success then result else nil
end

local function readScaleLimits(subRules) -- 1 equivalent call inferred from this helper
	if subRules.BuildMode ~= Enum.AvatarSettingsBuildMode.CustomBuild then
		return nil
	end

	return {
		height = subRules.CustomBuildHeight,
		width = subRules.CustomBuildWidth,
		head = subRules.CustomBuildHead,
		bodyType = subRules.CustomBuildBodyType,
		proportion = subRules.CustomBuildProportions,
	}
end

local function getInExperienceAvatarSettings(a, b)
	local function getAvatarSettings() -- 2 equivalent calls inferred from this helper
		return a or game:GetService("AvatarSettings")
	end
	local function getStarterPlayer() -- 2 equivalent calls inferred from this helper
		return b or game:GetService("StarterPlayer")
	end
	local instance = tryRead(function() -- inferred equivalent call
		return asAvatarRules(getAvatarSettings():FindFirstChild("DefaultAvatarRules")) -- inferred equivalent call
	end)
	local instance2 = tryRead(function() -- inferred equivalent call
		if not AvatarSettingsEngineFeatures.isPlaceAvatarRulesSupported() then
			return nil
		end
		local avatarRules = asAvatarRules(getStarterPlayer().PlaceAvatarRules) -- inferred equivalent call
		return if avatarRules and isWellFormed(avatarRules) then avatarRules else nil
	end)
	local function resolveSubRules(className: string) -- 5 equivalent calls inferred from this helper
		return tryRead(function() -- inferred equivalent call
			return instance2 and instance2:FindFirstChildWhichIsA(className)
		end) or tryRead(function() -- inferred equivalent call
			return instance and instance:FindFirstChildWhichIsA(className)
		end)
	end

	local result = tryRead(function() -- inferred equivalent call
		if AvatarSettingsEngineFeatures.isOverridesSchemaSupported() then
			return getAvatarSettings().RulesSchemaVersion -- inferred equivalent call
		end
		return nil
	end)
	local flag = result ~= nil and result >= 3
	local subRules = resolveSubRules("AvatarBodyRules") -- inferred equivalent call
	local subRules2 = resolveSubRules("AvatarAnimationRules") -- inferred equivalent call
	local avatarType = tryRead(function() -- inferred equivalent call
		if flag then
			return if subRules then subRules.AvatarType else nil
		end

		return if instance then instance.AvatarType else nil
	end)
	local assetOverrides = {}
	local function addOverrides(assetOverrides2) -- 5 equivalent calls inferred from this helper
		if not assetOverrides2 then
			return
		end

		for k, assetOverride in assetOverrides2 do
			if assetOverride >= 0 then
				assetOverrides[k] = assetOverride
			end
		end
	end
	if flag then
		local subRules3 = resolveSubRules("AvatarAccessoryRules") -- inferred equivalent call
		local subRules4 = resolveSubRules("AvatarClothingRules") -- inferred equivalent call
		addOverrides(tryRead(function() -- inferred equivalent call
			return if subRules then readBodyOverrides(subRules) else nil
		end))
		addOverrides(tryRead(function() -- inferred equivalent call
			return if subRules3 then readAccessoryOverrides(subRules3) else nil
		end))
		addOverrides(tryRead(function() -- inferred equivalent call
			return if subRules4 then readClothingOverrides(subRules4) else nil
		end))
		addOverrides(tryRead(function() -- inferred equivalent call
			if subRules4 and AvatarSettingsEngineFeatures.isClothingOverrideRenamesSupported() then
				return readRenamedClothingOverrides(subRules4)
			end
			return nil
		end))
	else
		for _, item in list do
			local subRules3 = resolveSubRules(item.className) -- inferred equivalent call
			local result2 = tryRead(function() -- inferred equivalent call
				return if subRules3 then subRules3[item.modeProperty] else nil
			end)
			if subRules3 and result2 and result2.Name ~= "PlayerChoice" then
				for _, slot in item.slots do
					local result3 = tryRead(function() -- inferred equivalent call
						if subRules3[slot.property .. "Enabled"] == true then
							return subRules3[slot.property .. "Id"]
						end
						return nil
					end)
					if result3 then
						addOverrides({ [slot.assetType] = result3 }) -- inferred equivalent call
					end
				end
			end
		end
	end

	return {
		avatarType = avatarType or tryRead(function() -- inferred equivalent call
			return getStarterPlayer().GameSettingsAvatar -- inferred equivalent call
		end),
		assetOverrides = assetOverrides,
		scaleLimits = tryRead(function() -- inferred equivalent call
			if subRules then
				return readScaleLimits(subRules) -- inferred equivalent call
			end
			return nil
		end),
		animationPacksMode = tryRead(function() -- inferred equivalent call
			return if subRules2 then subRules2.AnimationPacksMode else nil
		end),
	}
end

return getInExperienceAvatarSettings