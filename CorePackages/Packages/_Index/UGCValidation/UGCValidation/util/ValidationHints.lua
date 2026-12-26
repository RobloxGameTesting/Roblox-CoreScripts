local Package = script.Parent.Parent

local Constants = require(Package.Constants)

local Types = require(Package.util.Types)
local BoundsCalculator = require(Package.util.BoundsCalculator)
local BoundsDataUtils = require(Package.util.BoundsDataUtils)
local ParseContentIds = require(Package.util.ParseContentIds)
local getMeshInfo = require(Package.util.getMeshInfo)
local getMeshVerts = require(Package.util.getMeshVerts)

local ValidationHints = {}

local v = {
	MeshPart = { "MeshId" },
}

local v2 = {
	MeshPart = { MeshId = true },
}
local function validateMeshIds(instance, p)
	local v3 = {}
	local v4 = {}

	local parsed = ParseContentIds.parseWithErrorCheck(
		v4,
		v3,
		instance,
		v,
		v2,
		p
	)
	if not parsed then
		return false, { instance.Name .. " does not have a MeshId" }
	end
	return true
end

local function validateAllMeshParts(instances, p)
	for _, v in Constants.ASSET_TYPE_INFO do
		if not v.isBodyPart then
			continue
		end
		for name, subPart in pairs(v.subParts) do
			local instance = instances[name]
			if not instance or instance.ClassName ~= "MeshPart" then
				return false, { name .. " missing" }
			end

			if instance.Name ~= name then
				return false, { name .. " input data is incorrectly set-up" }
			end

			local success, result = validateMeshIds(instance, p)
			if not success then
				return false, result
			end

			local dict = { [subPart.rigAttachmentToParent.name] = 0 }
			local count = 1
			for text in subPart.otherAttachments do
				if string.find(text, "RigAttachment$") ~= nil then
					dict[text] = 0
					count += 1
				end
			end

			local count2 = 0
			for _, child in instance:GetChildren() do
				if child.ClassName ~= "Attachment" or not dict[child.Name] then
					continue
				end
				if dict[child.Name] == 1 then
					return false, { name .. " has duplicate rig attachments: " .. child.Name }
				end
				dict[child.Name] = dict[child.Name] + 1
				count2 += 1
			end

			if count2 ~= count then
				return false, { "Missing rig attachments" }
			end
		end
	end
	return true
end

local function isWindowValid(min: number, max: number): boolean -- 3 equivalent calls inferred from this helper
	return min <= max
end

local keys = { "X", "Y", "Z" }
local function calculateScalingWindow(p, bounds)
	local scalingWindow = {}
	local meshSize, _, overallSize = BoundsDataUtils.calculateBoundsDimensions(p)

	scalingWindow.meshSize = meshSize
	scalingWindow.overallSize = overallSize
	scalingWindow.scaleTypes = {}

	for k, bound in bounds do
		local scaleType = {
			max = math.huge,
			min = -math.huge,
		}
		for _, key in keys do
			scaleType[key] = {
				min = 0.00005 + bound.minSize[key] / meshSize[key],
				max = bound.maxSize[key] / overallSize[key] - 0.00005,
			}
			scaleType[key].ok = isWindowValid(scaleType[key].min, scaleType[key].max) -- inferred equivalent call
			scaleType.max = math.min(scaleType.max, scaleType[key].max)
			scaleType.min = math.max(scaleType.min, scaleType[key].min)
		end
		scaleType.ok = isWindowValid(scaleType.min, scaleType.max) -- inferred equivalent call
		scalingWindow.scaleTypes[k] = scaleType
	end
	return scalingWindow
end

local function combineScalingWindows(scalingWindowsByName)
	local result = {}
	for _, scalingWindow in scalingWindowsByName do
		for k, scaleType in scalingWindow.scaleTypes do
			result[k] = result[k] or {
				max = math.huge,
				min = -math.huge,
			}
			result[k].max = math.min(result[k].max, scaleType.max)
			result[k].min = math.max(result[k].min, scaleType.min)
		end
	end
	return result
end

local function createFinalResults(scalingWindow)
	local finalResults = {
		meshSize = scalingWindow.meshSize,
		overallSize = scalingWindow.overallSize,
	}
	for k, scaleType in scalingWindow.scaleTypes do
		local finalResult = {}

		for _, key in keys do
			finalResult[key] = scaleType[key]
		end
		finalResult.ok = scaleType.ok
		finalResult.min = scaleType.min
		finalResult.max = scaleType.max

		finalResults[k] = finalResult
	end
	return finalResults
end

function ValidationHints.preprocessDataAsync(instances, p)
	local success, errors = validateAllMeshParts(instances, p)
	if not success then
		return {
			ok = false,
			errors = errors,
		}
	end

	local meshData = {}
	for _, v in Constants.ASSET_TYPE_INFO do
		if not v.isBodyPart then
			continue
		end
		for k in v.subParts do
			assert(instances[k].ClassName == "MeshPart")
			local instance = instances[k]

			local meshInfo, errors2, v3 = getMeshInfo(instance, Constants.MESH_CONTENT_TYPE.RENDER_MESH, p)
			if not meshInfo then
				return {
					ok = false,
					errors = errors2,
				}
			end

			meshData[instance.MeshId] = {}
			local entry = meshData[instance.MeshId]

			local meshVerts, errors3, verts = getMeshVerts(v3, p)
			if not meshVerts then
				return {
					ok = false,
					errors = errors3,
				}
			end
			entry.verts = verts
		end
	end
	return {
		ok = true,
		cache = { meshData = meshData },
	}
end

function ValidationHints.isPreprocessDataCached(dict, p): boolean
	local meshData = p.meshData
	for _, v in Constants.ASSET_TYPE_INFO do
		if not v.isBodyPart then
			continue
		end
		for k in pairs(v.subParts) do
			local entry = dict[k]
			if not entry or entry.ClassName ~= "MeshPart" then
				continue
			end
			if entry.MeshId == "" then
				continue
			end

			if not meshData then
				return false
			end

			local entry2 = meshData[entry.MeshId]
			if not entry2 then
				return false
			end

			if not entry2.verts then
				return false
			end
		end
	end
	return true
end

function ValidationHints.calculateScaleToValidateBoundsAsync(instances, p, p2)
	local success, errors = validateAllMeshParts(instances, p)
	if not success then
		return {
			ok = false,
			errors = errors,
		}
	end

	local individualFullBodyPartsData, errors2, v = BoundsCalculator.calculateIndividualFullBodyPartsData(
		instances,
		p,
		p2,
		true
	)
	if not individualFullBodyPartsData then
		return {
			ok = false,
			errors = errors2 or { "Errors calculating parts metrics" },
		}
	end

	local v3 = {}
	for _, v4 in v do
		v3 = BoundsDataUtils.combineBounds(v3, v4.boundsData)
	end
	local scalingWindowsByName = {}
	scalingWindowsByName.FullBody = calculateScalingWindow(v3, Constants.FULL_BODY_BOUNDS)

	for k, v4 in Constants.ASSET_TYPE_INFO do
		if not v4.isBodyPart then
			continue
		end

		local v5 = {}
		for k2 in v4.subParts do
			v5 = BoundsDataUtils.combineBounds(v5, v[k2].boundsData)
		end
		scalingWindowsByName[k.Name] = calculateScalingWindow(v5, Constants.ASSET_TYPE_INFO[k].bounds)
	end

	local scale
	local scaleType
	for k, v4 in combineScalingWindows(scalingWindowsByName) do
		if not isWindowValid(v4.min, v4.max) then -- inferred equivalent call
			continue
		end

		if v4.min <= 1 and v4.max >= 1 then
			scale = 1
			scaleType = k
			break
		end

		local v5 = if math.abs(1 - v4.min) < math.abs(1 - v4.max) then v4.min else v4.max

		if not scale or math.abs(1 - v5) < math.abs(1 - scale) then
			scale = v5
			scaleType = k
		end
	end

	local finalResults = { ok = true }
	finalResults.Overall = {
		ok = scale ~= nil,
		scale = scale,
		scaleType = scaleType,
	}

	for k, scalingWindow in scalingWindowsByName do
		finalResults[k] = createFinalResults(scalingWindow)
	end
	return finalResults
end

return ValidationHints