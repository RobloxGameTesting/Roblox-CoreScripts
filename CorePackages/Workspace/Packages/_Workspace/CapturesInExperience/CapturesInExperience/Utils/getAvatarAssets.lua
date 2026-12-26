local parent = script.Parent.Parent

local Players = game:GetService("Players")

local Constants = require(parent.Constants)

local function getLocalPlayerCharacter() -- 1 equivalent call inferred from this helper
	local localPlayer = Players.LocalPlayer
	if not localPlayer then
		return nil
	end

	return localPlayer.Character
end

return function(instance)
	local result = {}
	local set = {}
	if not instance then
		instance = getLocalPlayerCharacter() -- inferred equivalent call
	end

	if not instance then
		return result
	end

	local humanoid = instance:FindFirstChildOfClass("Humanoid")
	if not humanoid then
		return result
	end

	local humanoidDescription = humanoid:FindFirstChildOfClass("HumanoidDescription")
	if not humanoidDescription then
		return result
	end

	for k, key in Constants.AssetTypeIdStringToHumanoidDescriptionProp do
		if Constants.AssetTypeIdToAccessoryTypeEnum[k] ~= nil then
			continue
		end

		for _, v in string.split(humanoidDescription[key] or "") do
			local number = tonumber(v)
			if number and number ~= 0 and not set[number] then
				set[number] = true
				table.insert(result, number)
			end
		end
	end

	local accessories = humanoidDescription:GetAccessories(true)
	for _, accessory in accessories do
		if accessory.AssetId and accessory.AssetId ~= 0 and not set[accessory.AssetId] then
			set[accessory.AssetId] = true
			table.insert(result, accessory.AssetId)
		end
	end

	return result
end