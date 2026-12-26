local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local FeedTypes = require(Moments.Components.Feed.FeedTypes)
local decodeMomentSceneProto = require(script.Parent.decodeMomentSceneProto)

local function defaultDeserializeInstancesAsync(buf: buffer)
	return game:GetService("SerializationService"):DeserializeInstancesAsync(buf)
end

local function defaultBase64Decode(buf: buffer)
	return game:GetService("EncodingService"):Base64Decode(buf)
end

local function defaultDecodeMomentScene(buf: buffer)
	return decodeMomentSceneProto(buf)
end

local function defaultDestroyInstance(instance)
	instance:Destroy()
end

local function destroyRoots(deserializedInstances, destroyInstance)
	for _, deserializedInstance in deserializedInstances do
		pcall(function()
			destroyInstance(deserializedInstance)
		end)
	end
end

local function findRecipeValue(deserializedInstances): Instance?
	for _, deserializedInstance in deserializedInstances do
		local instance
		if deserializedInstance.Name == "MomentScene" then
			instance = deserializedInstance
		else
			instance = deserializedInstance:FindFirstChild("MomentScene", true)
		end
		if instance ~= nil then
			local momentSceneData = instance:FindFirstChild("MomentSceneData")
			if momentSceneData ~= nil and momentSceneData:IsA("StringValue") then
				return momentSceneData
			end
		end
	end
	return nil
end

local function optionalPositiveNumber(id) -- 4 equivalent calls inferred from this helper
	return if typeof(id) == "number" and id > 0 then id else nil
end

local function parseMomentScenesAsset(deserializedInstances, p: number)
	local parseSceneAsset = require(parent.MomentScenes).parseSceneAsset
	for _, deserializedInstance in deserializedInstances do
		local sceneAsset = parseSceneAsset(deserializedInstance)
		if sceneAsset.type ~= nil or next(sceneAsset.args) ~= nil then
			local kind = sceneAsset.type or "AvatarMoment"
			if kind ~= "AvatarMoment" then
				error(`Inline MomentScene type {kind} is not AvatarMoment`)
			end
			local optionalPositiveNumber2 = optionalPositiveNumber(sceneAsset.args.outfitId) -- inferred equivalent call
			if optionalPositiveNumber2 == nil then
				error("Inline MomentScene has no valid outfit id")
			end
			if optionalPositiveNumber2 ~= p then
				error(`MomentScene outfit {optionalPositiveNumber2} does not match Post annotation {p}`)
			end
			return {
				type = "AvatarMoment",
				args = sceneAsset.args,
			}
		end
	end
	error("Inline MomentScene RBXM has neither MomentScene/MomentSceneData nor a MomentScenes Type/Args folder")
end

local function optionalUtf8String(emote_name)
	local v
	if typeof(emote_name) == "buffer" then
		v = buffer.tostring(emote_name)
	elseif typeof(emote_name) == "string" then
		v = emote_name
	else
		v = ""
	end

	if v == "" then
		return nil
	end
	if utf8.len(v) == nil then
		error("MomentScene emote_name is not valid UTF-8")
	end
	return v
end

local function decodeInlineMomentScene(buf: buffer, p: number, options)
	if buffer.len(buf) == 0 then
		error("Inline MomentScene RBXM is empty")
	end
	if p <= 0 then
		error("Avatar annotation has no valid outfit id")
	end

	local options2 = options or {}

	local deserializeInstancesAsync = options2.deserializeInstancesAsync or defaultDeserializeInstancesAsync

	local base64Decode = options2.base64Decode or defaultBase64Decode
	local decodeMomentScene = options2.decodeMomentScene or defaultDecodeMomentScene
	local destroyInstance = options2.destroyInstance or defaultDestroyInstance
	local deserializedInstances = {}

	local success, result = pcall(function()
		deserializedInstances = deserializeInstancesAsync(buf)
		local recipeValue = findRecipeValue(deserializedInstances)
		if recipeValue == nil then
			return parseMomentScenesAsset(deserializedInstances, p)
		end
		local value = recipeValue.Value
		if value == "" then
			error("MomentSceneData is empty")
		end
		local result = base64Decode(buffer.fromstring(value))
		local momentScene = decodeMomentScene(result)
		local outfitId = optionalPositiveNumber(momentScene.outfit_id) -- inferred equivalent call
		if outfitId == nil then
			error("MomentScene recipe has no valid outfit id")
		end
		if outfitId ~= p then
			error(`MomentScene outfit {outfitId} does not match Post annotation {p}`)
		end

		return {
			type = "AvatarMoment",
			args = {
				outfitId = outfitId,
				emoteId = optionalPositiveNumber(momentScene.emote_asset_id), -- inferred equivalent call
				backgroundAssetId = optionalPositiveNumber(momentScene.background_asset_id), -- inferred equivalent call
				emote = optionalUtf8String(momentScene.emote_name),
			},
		}
	end)

	destroyRoots(deserializedInstances, destroyInstance)
	if not success then
		error(result)
	end
	return result
end

return decodeInlineMomentScene