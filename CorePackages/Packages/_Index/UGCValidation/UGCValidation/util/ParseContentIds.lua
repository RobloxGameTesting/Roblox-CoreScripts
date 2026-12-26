local Package = script.Parent.Parent

local Constants = require(Package.Constants)
local FailureReasonsAccumulator = require(Package.util.FailureReasonsAccumulator)

local getFFlagUGCValidateVersionedContentIds = require(Package.flags.getFFlagUGCValidateVersionedContentIds)

local ParseContentIds = {}

local function getRbxAssetId(text) -- 2 equivalent calls inferred from this helper
	local rbxAssetId = string.match(text, "^rbxassetid://(%d+)$")
	return rbxAssetId
end

local function getAssetUrlId(text)
	text = string.match(text, "^https?://www%.(.+)") or string.match(text, "^https?://(.+)")
	if not text then
		return nil
	end
	text = string.match(text, "^sitetest%d%.robloxlabs(.+)") or string.match(text, "^roblox(.+)")
	if not text then
		return nil
	end

	local result = string.match(text, "^%.com//?asset/%?id=(%d+)$")
	return result
end

local function getAssetDeliveryAssetUrlId(text)
	text = string.match(text, "^https?://assetdelivery%.(.+)")
	if not text then
		return nil
	end
	text = string.match(text, "^sitetest%d%.robloxlabs(.+)") or string.match(text, "^roblox(.+)")
	if not text then
		return nil
	end
	local result = string.match(text, "^%.com/v1/asset/%?id=(%d+)$")
	return result
end

local function splitVersionPin(text: string) -- 1 equivalent call inferred from this helper
	local match, text2, match2 = string.match(text, "^(.*)&(%a+)=(%d+)$")
	if match == nil or string.lower(text2) ~= "version" or #match2 > 10 then
		return text, nil
	end

	local number = tonumber(match2)
	if number == nil or number < 1 then
		return text, nil
	end
	return match, number
end

local function tryParseVersionedContentId(text: string)
	local text2, v = splitVersionPin(text) -- inferred equivalent call
	local result = string.match(text2, "^%d+$")
	if result ~= nil and v ~= nil then
		return nil, nil
	end

	local text3 = result or getRbxAssetId(text2) or getAssetUrlId(text2) or getAssetDeliveryAssetUrlId(text2) -- inferred equivalent call
	if text3 == nil then
		return nil, nil
	end
	return string.gsub(text3, "^0+(%d)", "%1"), v
end

local function tryGetAssetIdFromContentIdInternal(text)
	if getFFlagUGCValidateVersionedContentIds() then
		return (tryParseVersionedContentId(text))
	end

	local number = tonumber(text)
	if number ~= nil then
		return number
	end
	local rbxAssetId = getRbxAssetId(text) -- inferred equivalent call
	if rbxAssetId ~= nil then
		return rbxAssetId
	end

	local assetUrlId = getAssetUrlId(text)
	if assetUrlId ~= nil then
		return assetUrlId
	end

	local assetDeliveryAssetUrlId = getAssetDeliveryAssetUrlId(text)
	if assetDeliveryAssetUrlId ~= nil then
		return assetDeliveryAssetUrlId
	end

	return nil
end

local function hasInExpCreatedEditableInstance(key, fieldName, data): boolean -- 1 equivalent call inferred from this helper
	if not data then
		return false
	end

	if not data.allowEditableInstances then
		return false
	end

	local editableImage = data.editableImages[key]
	if editableImage and editableImage[fieldName] and editableImage[fieldName].instance then
		return true
	end

	local editableMesh = data.editableMeshes[key]
	if editableMesh and editableMesh[fieldName] and editableMesh[fieldName].instance then
		return true
	end

	return false
end

local function parseContentId(list, byAssetId, list2, instance, fieldName, flag, data)
	local text = instance[fieldName]

	if text == "" then
		if hasInExpCreatedEditableInstance(instance, fieldName, data) then -- inferred equivalent call
			if list2 then
				table.insert(list2, { fieldName = fieldName, instance = instance })
			end
		elseif flag then
			return false, { string.format("%s.%s cannot be empty", instance:GetFullName(), fieldName) }
		end

		return true
	end

	local assetId = tryGetAssetIdFromContentIdInternal(text)
	if assetId == nil then
		return false, { string.format(
				"Could not parse ContentId %s in %s.%s. Please make sure you are using a valid URL with a valid ID.",
				text,
				instance:GetFullName(),
				fieldName
			) }
	end

	if byAssetId[assetId] == nil then
		byAssetId[assetId] = {
			fieldName = fieldName,
			instance = instance,
		}
		table.insert(list, assetId)
	end

	if list2 then
		table.insert(list2, { fieldName = fieldName, instance = instance, id = assetId })
	end

	return true
end

local function parseWithErrorCheckInternal(list, p, list2, descendant, byClassName, byClassName2, data)
	byClassName = byClassName or Constants.CONTENT_ID_FIELDS
	local failureReasonsAccumulator = FailureReasonsAccumulator.new()

	local descendants = descendant:GetDescendants()
	table.insert(descendants, descendant)

	for _, descendant2 in pairs(descendants) do
		local list3 = byClassName[descendant2.ClassName]
		if list3 then
			local v = byClassName2 and byClassName2[descendant2.ClassName]
			for _, fieldName in ipairs(list3) do
				failureReasonsAccumulator:updateReasons(parseContentId(
					list,
					p,
					list2,
					descendant2,
					fieldName,
					v and v[fieldName],
					data
				))
			end
		end
	end

	return failureReasonsAccumulator:getFinalResults()
end

function ParseContentIds.tryGetAssetIdFromContentId(text: string)
	return tryGetAssetIdFromContentIdInternal(text)
end

function ParseContentIds.tryParseContentId(text: string)
	if getFFlagUGCValidateVersionedContentIds() then
		return tryParseVersionedContentId(text)
	end
	return tryGetAssetIdFromContentIdInternal(text), nil
end

function ParseContentIds.getReferenceKey(assetId: string, version: number?): string
	if version == nil then
		return assetId
	end
	return string.format("%s&version=%d", assetId, version)
end

function ParseContentIds.toAssetUri(assetId: string, version: number?)
	return "rbxassetid://" .. ParseContentIds.getReferenceKey(assetId, version)
end

function ParseContentIds.getDistinctReferences(entries)
	local distinctReferences = {}
	local referenceKeySet = {}
	for assetId, entry in entries do
		for _, entry2 in entry do
			local referenceKey = ParseContentIds.getReferenceKey(assetId, entry2.version)
			if referenceKeySet[referenceKey] then
				continue
			end
			referenceKeySet[referenceKey] = true
			table.insert(distinctReferences, {
				key = referenceKey,
				uri = ParseContentIds.toAssetUri(assetId, entry2.version),
				assetId = assetId,
				entry = entry2,
			})
		end
	end
	return distinctReferences
end

function ParseContentIds.parseWithErrorCheck(list, p, instance, p2, p3, p4)
	return parseWithErrorCheckInternal(
		list,
		p,
		nil,
		instance,
		p2,
		p3,
		p4
	)
end

function ParseContentIds.parse(instance, p, p2)
	local v = {}
	local list = {}
	local list2 = {}

	local result = parseWithErrorCheckInternal(list, v, list2, instance, p, nil, p2)

	assert(result)
	return list2
end

return ParseContentIds