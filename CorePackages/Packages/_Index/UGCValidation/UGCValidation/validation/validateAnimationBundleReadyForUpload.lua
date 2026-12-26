local Package = script.Parent.Parent

local Promise = require(Package.Parent.Promise)

local Constants = require(Package.Constants)
local BundlesMetadata = require(Package.util.BundlesMetadata)
local Types = require(Package.util.Types)
local ErrorSourceStrings = require(Package.validationSystem.ErrorSourceStrings)
local createEditableInstancesForContext = require(Package.util.createEditableInstancesForContext)
local destroyEditableInstances = require(Package.util.destroyEditableInstances)

local validateBundleReadyForUpload = require(Package.validation.validateBundleReadyForUpload)

local LegacyValidationAdapter = require(Package.util.LegacyValidationAdapter)
local HttpService = game:GetService("HttpService")

local function hasExactStringValueNames(folder, stringValueNames): boolean
	local stringValueNameSet = {}
	for _, stringValueName in stringValueNames do
		stringValueNameSet[stringValueName] = true
	end

	local nameSet = {}
	for _, stringValue in folder:GetChildren() do
		if stringValue:IsA("StringValue") then
			if not stringValueNameSet[stringValue.Name] or nameSet[stringValue.Name] then
				return false
			end
			nameSet[stringValue.Name] = true
		end
	end

	for _, stringValueName in stringValueNames do
		if not nameSet[stringValueName] then
			return false
		end
	end

	return true
end

local function validateAnimationBundleReadyForUpload(
	model,
	dict,
	key: string,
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

	local dict2 = {}
	if Constants.ANIMATION_ASSET_INFO then
		local names = {}
		local names2 = {}

		local folderSet = {}

		for k, v in Constants.ANIMATION_ASSET_INFO do
			local found = false
			for _, folder in model:GetChildren() do
				local exactStringValueNames = folder.Name == "R15Anim"
					and folder:IsA("Folder")
					and hasExactStringValueNames(folder, v.stringValueNames)

				if not folderSet[folder] and exactStringValueNames then
					dict2[k] = { folder }
					folderSet[folder] = true
					found = true
					break
				end
			end

			if not found then
				table.insert(names2, k.Name)
			end
		end

		for _, child in model:GetChildren() do
			if not folderSet[child] and child.Name ~= "R15Anim" then
				table.insert(names, child.Name)
			end
		end

		if #names2 > 0 then
			local message = string.gsub(
				ErrorSourceStrings.Values.AnimationPack_InvalidR15AnimChildren,
				"{missingAnimationTypes}",
				table.concat(names2, ", ")
			)
			local v = {
				errors = {
					{
						assetType = nil,
						error = {
							type = "message",
							message = message,
						},
					},
				},
				pieces = {},
			}
			return Promise.resolve(v)
		end

		if #names > 0 then
			local message = string.gsub(
				ErrorSourceStrings.Values.AnimationPack_UnexpectedBundleChildren,
				"{unexpectedNames}",
				table.concat(names, ", ")
			)
			local v = {
				errors = {
					{
						assetType = nil,
						error = {
							type = "message",
							message = message,
						},
					},
				},
				pieces = {},
			}
			return Promise.resolve(v)
		end
	end

	local dict3 = {}

	local errors = {}
	local pieces = {}

	for k, settings in dict[key].allowedAssetTypeSettings do
		local assetType = assert(Enum.AssetType[k], "Asset type name doesn't map to an enum item")

		if not settings.isEligibleForUpload then
			continue
		end

		local entry = dict2[assetType]
		local instance = entry and entry[1]

		dict3[assetType] = {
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

	if Constants.ANIMATION_ASSET_INFO then
		for k, _ in Constants.ANIMATION_ASSET_INFO do
			if dict3[k] then
				table.insert(pieces, dict3[k])
			end
		end
	end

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
		local studioRFUAssetValidation, messages
		local success, result = createEditableInstancesForContext.processAll(instances, allowEditableInstances)
		if success then
			state.editableMeshes = result.editableMeshes
			state.editableImages = result.editableImages

			studioRFUAssetValidation, messages = LegacyValidationAdapter.studioRFUAssetValidation(
				state,
				guid,
				true,
				nil
			)

			destroyEditableInstances(state.editableMeshes, state.editableImages)
		else
			messages = result
			studioRFUAssetValidation = false
		end

		v = table.clone(v)
		v.errors = table.clone(v.errors)

		if not studioRFUAssetValidation then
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

			local studioRFUBundleValidation, messages
			local success, result = createEditableInstancesForContext.processAll(
				allSelectedInstances,
				allowEditableInstances
			)
			if success then
				state.editableMeshes = result.editableMeshes
				state.editableImages = result.editableImages

				studioRFUBundleValidation, messages = LegacyValidationAdapter.studioRFUBundleValidation(
					fullBodyData,
					Enum.BundleType.Animations,
					state,
					guid,
					true,
					nil
				)

				destroyEditableInstances(
					state.editableMeshes,
					state.editableImages
				)
			else
				messages = result
				studioRFUBundleValidation = false
			end

			if not studioRFUBundleValidation then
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
		end)
		:andThen(function()
			return v
		end)
end

return validateAnimationBundleReadyForUpload