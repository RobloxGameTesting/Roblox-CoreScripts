local Package = script.Parent.Parent

local Promise = require(Package.Parent.Promise)

local BundlesMetadata = require(Package.util.BundlesMetadata)
local Types = require(Package.util.Types)
local createEditableInstancesForContext = require(Package.util.createEditableInstancesForContext)
local destroyEditableInstances = require(Package.util.destroyEditableInstances)
local createUGCBodyPartFolders = require(Package.util.createUGCBodyPartFolders)
local fixUpPreValidation = require(Package.util.fixUpPreValidation)

local validateInternal = require(Package.validation.validateInternal)
local validateShoes = require(Package.validation.validateShoes)
local validateBundleReadyForUpload = require(Package.validation.validateBundleReadyForUpload)

local defineFastFlag = game:DefineFastFlag("ValidateFullShoesBundleStudio", false)
local LegacyValidationAdapter = require(Package.util.LegacyValidationAdapter)
local HttpService = game:GetService("HttpService")

local function validateShoesBundleReadyForUpload(
	model,
	dict,
	key,
	callback,
	allowEditableInstances: boolean?,
	bypassFlags
)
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

	local leftShoeAccessory = model:FindFirstChild("LeftShoeAccessory")
	local rightShoeAccessory = model:FindFirstChild("RightShoeAccessory")

	if
		not (
			leftShoeAccessory
			and leftShoeAccessory:IsA("Accessory")
			and rightShoeAccessory
			and rightShoeAccessory:IsA("Accessory")
		)
	then
		local options = {
			errors = {
				{
					assetType = nil,
					error = {
						type = "message",
						message = "Shoes must of type 'Accessory' and names must be 'LeftShoeAccessory' and 'RightShoeAccessory'",
					},
				},
			},

			pieces = {},
		}

		return Promise.resolve(options)
	end

	local byAssetType = {
		[Enum.AssetType.LeftShoeAccessory] = { fixUpPreValidation(leftShoeAccessory) },
		[Enum.AssetType.RightShoeAccessory] = { fixUpPreValidation(rightShoeAccessory) },
	}

	local dict2 = {}

	local errors = {}
	local pieces = {}

	for k, settings in dict[key].allowedAssetTypeSettings do
		local assetType = assert(Enum.AssetType[k], "Asset type name doesn't map to an enum item")

		if not settings.isEligibleForUpload then
			continue
		end

		local entry = byAssetType[assetType]
		local instance = entry and entry[1]

		dict2[assetType] = {
			assetType = assetType,
			instance = instance,
			settings = settings,
			status = instance == nil and "finished" or "pending",
		}

		if instance == nil then
			table.insert(errors, {
				assetType = assetType,
				error = { type = "notFound" },
			})
		end
	end

	table.insert(pieces, dict2[Enum.AssetType.LeftShoeAccessory])
	table.insert(pieces, dict2[Enum.AssetType.RightShoeAccessory])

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

		assert(piece.instance ~= nil, "Unfinished piece doesn't have an instance")

		local instances = { piece.instance }
		local state = {
			instances = instances,
			assetTypeEnum = piece.assetType,
			allowEditableInstances = allowEditableInstances,
			bypassFlags = bypassFlags,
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
			if defineFastFlag then
				local function createFullBodyData(pieces)
					local fullBodyData = {}
					for _, piece in pieces do
						table.insert(fullBodyData, {
							assetTypeEnum = piece.assetType,
							allSelectedInstances = if piece.instance then { piece.instance } else {},
						})
					end
					return fullBodyData
				end

				local fullBodyData = createFullBodyData(v.pieces)

				local state = {
					fullBodyData = fullBodyData,
					isServer = false,
					allowEditableInstances = allowEditableInstances,
					bypassFlags = bypassFlags,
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

					v2, messages = validateShoes(state)
					v2, messages = LegacyValidationAdapter.studioRFUBundleValidation(
						fullBodyData,
						Enum.BundleType.Shoes,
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
			end
			callback(v)
		end)
		:andThen(function()
			return v
		end)
end

return validateShoesBundleReadyForUpload