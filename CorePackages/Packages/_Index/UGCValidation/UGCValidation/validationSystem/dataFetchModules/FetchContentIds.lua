local Package = script.Parent.Parent.Parent

local Constants = require(Package.Constants)
local ParseContentIds = require(Package.util.ParseContentIds)
local Types = require(Package.util.Types)

local getFFlagUGCValidateVersionedContentIds = require(Package.flags.getFFlagUGCValidateVersionedContentIds)

local FetchContentIds = {}

function FetchContentIds.getData(p)
	local rootInstance = p.rootInstance
	local data = {}

	local descendants = rootInstance:GetDescendants()
	table.insert(descendants, rootInstance)

	for _, instance in descendants do
		local contentIdField = Constants.CONTENT_ID_FIELDS[instance.ClassName]
		if not contentIdField then
			continue
		end

		for _, fieldName in contentIdField do
			local entry = instance[fieldName]
			if entry ~= "" then
				local id
				local version
				if getFFlagUGCValidateVersionedContentIds() then
					id, version = ParseContentIds.tryParseContentId(entry)
				else
					id = ParseContentIds.tryGetAssetIdFromContentId(entry)
				end
				if id ~= nil then
					if data[id] == nil then
						data[id] = {}
					end
					table.insert(data[id], { fieldName = fieldName, instance = instance, version = version })
				end
			end
		end
		local fieldNames = Constants.CONTENT_FIELDS_WITHOUT_CONTENTID[instance.ClassName]
		if not fieldNames then
			continue
		end

		for _, fieldName in fieldNames do
			local entry = instance[fieldName]
			if entry.SourceType == Enum.ContentSourceType.Uri then
				local id
				local version
				if getFFlagUGCValidateVersionedContentIds() then
					id, version = ParseContentIds.tryParseContentId(entry.Uri)
				else
					id = ParseContentIds.tryGetAssetIdFromContentId(entry.Uri)
				end
				if id ~= nil then
					if data[id] == nil then
						data[id] = {}
					end
					table.insert(data[id], { fieldName = fieldName, instance = instance, version = version })
				end
			end
		end
	end
	return data
end

return FetchContentIds