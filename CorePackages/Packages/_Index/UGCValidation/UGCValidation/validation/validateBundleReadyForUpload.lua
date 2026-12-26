local Package = script.Parent.Parent

local Promise = require(Package.Parent.Promise)

local ConstantsInterface = require(Package.ConstantsInterface)

local BundlesMetadata = require(Package.util.BundlesMetadata)
local Types = require(Package.util.Types)
local createEditableInstancesForContext = require(Package.util.createEditableInstancesForContext)
local destroyEditableInstances = require(Package.util.destroyEditableInstances)
local createUGCBodyPartFolders = require(Package.util.createUGCBodyPartFolders)
local fixUpPreValidation = require(Package.util.fixUpPreValidation)
local validateInternal = require(Package.validation.validateInternal)
local validateFullBody = require(Package.validation.validateFullBody)

local LegacyValidationAdapter = require(Package.util.LegacyValidationAdapter)
local HttpService = game:GetService("HttpService")

local list = {
	Enum.AssetType.DynamicHead,
	Enum.AssetType.Torso,
	Enum.AssetType.LeftArm,
	Enum.AssetType.RightArm,
	Enum.AssetType.LeftLeg,
	Enum.AssetType.RightLeg,
	Enum.AssetType.HairAccessory,
	Enum.AssetType.EyebrowAccessory,
	Enum.AssetType.EyelashAccessory,
}

local function validateBundleReadyForUpload(model, dict, key, callback, allowEditableInstances: boolean?, bypassFlags)
	callback = callback or function() end
	assert(callback ~= nil, "Luau")

	if not model:IsA("Model") then
		local options = {
			errors = {
				{
					assetType = nil,
					error = {
						type = "message",
						message = "Invalid root instance, must be a model",
					},
				},
			},

			pieces = {},
		}

		return Promise.resolve(options)
	end

	model = fixUpPreValidation(model)

	local ugcBodyPartFolders = createUGCBodyPartFolders(model, dict, key, false)

	local errors = {}
	local pieces = {}

	for k, settings in dict[key].allowedAssetTypeSettings do
		local assetType = assert(Enum.AssetType[k], "Asset type name doesn't map to an enum item")

		if not settings.isEligibleForUpload then
			continue
		end

		assert(
			settings.minimumQuantity == 0 or settings.minimumQuantity == 1,
			"Invalid minimum quantity, createUGCBodyParts folder is a dictionary and will only ever give one."
		)

		assert(
			settings.maximumQuantity == 0 or settings.maximumQuantity == 1,
			"Invalid maximum quantity, createUGCBodyParts folder is a dictionary and will only ever give one."
		)

		local ugcBodyPartFolder = ugcBodyPartFolders[assetType]
		local instance = ugcBodyPartFolder and ugcBodyPartFolder[1]

		if settings.minimumQuantity == 0 and instance == nil then
			continue
		end

		table.insert(pieces, {
			assetType = assetType,
			instance = instance,
			settings = settings,
			status = instance == nil and "finished" or "pending",
		})

		if instance == nil then
			table.insert(errors, {
				assetType = assetType,
				error = { type = "notFound" },
			})
		end
	end

	table.sort(pieces, function(a, b): boolean
		local index = table.find(list, a.assetType) or math.huge
		local index2 = table.find(list, b.assetType) or math.huge

		return index < index2
	end)

	local v = {
		errors = errors,
		pieces = pieces,
	}

	callback(v)
	local guid = HttpService:GenerateGUID()

	return Promise.each(pieces, function(piece, key: number)
		if piece.status == "finished" then
			return
		end

		assert(piece.instance ~= nil, "Unfinished piece doesn't have an instnace")

		local instances = { piece.instance }
		local state = {
			instances = instances,
			assetTypeEnum = piece.assetType,
			allowUnreviewedAssets = false,
			isServer = false,
			isAsync = false,
			allowEditableInstances = allowEditableInstances,
			bypassFlags = bypassFlags,
			validateMeshPartAccessories = true,
			requireAllFolders = false,
		}

		local v2, messages
		local success, result = createEditableInstancesForContext.processAll(instances, allowEditableInstances)

		if success then
			state.editableMeshes = result.editableMeshes
			state.editableImages = result.editableImages

			v2, messages = validateInternal(state)
			v2, messages = LegacyValidationAdapter.studioRFUAssetValidation(
				state,
				guid,
				v2,
				messages
			)

			destroyEditableInstances(state.editableMeshes, state.editableImages)
		else
			messages = result
			v2 = false
		end

		v = table.clone(v)
		v.errors = table.clone(v.errors)

		if not v2 then
			assert(messages ~= nil, "Failure without errors")
			for _, message in messages do
				table.insert(v.errors, {
					assetType = piece.assetType,
					error = {
						type = "message",
						message = message,
					},
				})
			end
		end

		v.pieces = table.clone(v.pieces)
		v.pieces[key].status = "finished"

		callback(v)
	end)
		:andThen(function()
			if key == "Body" then
				local function createFullBodyData(pieces)
					local fullBodyData = {}
					for _, piece in pieces do
						if ConstantsInterface.isBodyPart(piece.assetType) then
							table.insert(fullBodyData, {
								assetTypeEnum = piece.assetType,
								allSelectedInstances = if piece.instance then { piece.instance } else {},
							})
						end
					end
					return fullBodyData
				end

				local fullBodyData = createFullBodyData(v.pieces)

				local state = {
					fullBodyData = fullBodyData,
					isServer = false,
					allowEditableInstances = allowEditableInstances,
					bypassFlags = bypassFlags,
					validateMeshPartAccessories = false,
					requireAllFolders = false,
				}

				local allSelectedInstances = {}
				for _, v2 in fullBodyData do
					for _, allSelectedInstance in v2.allSelectedInstances do
						table.insert(allSelectedInstances, allSelectedInstance)
					end
				end

				local v2, messages
				local success, result = createEditableInstancesForContext.processAll(
					allSelectedInstances,
					allowEditableInstances
				)
				if success then
					state.editableMeshes = result.editableMeshes
					state.editableImages = result.editableImages

					v2, messages = validateFullBody(state)
					v2, messages = LegacyValidationAdapter.studioRFUBundleValidation(
						fullBodyData,
						Enum.BundleType.BodyParts,
						state,
						guid,
						v2,
						messages
					)

					destroyEditableInstances(
						state.editableMeshes,
						state.editableImages
					)
				else
					messages = result
					v2 = false
				end

				if not v2 then
					v = table.clone(v)
					v.errors = table.clone(v.errors)

					assert(messages and #messages > 0, "There should always be a reason for failure")
					for _, message in messages do
						table.insert(v.errors, {
							assetType = nil,
							error = {
								type = "message",
								message = message,
							},
						})
					end
				end
				callback(v)
			end
		end)
		:andThen(function()
			return v
		end)
end

return validateBundleReadyForUpload