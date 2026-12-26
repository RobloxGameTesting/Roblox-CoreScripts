local SduiCoreSystem = script:FindFirstAncestor("SduiCoreSystem")

local parent = SduiCoreSystem.Parent
local ServiceContractsProto = require(parent.ServiceContractsProto)

local tryGetPathFromData = require(SduiCoreSystem.ClientBinding.tryGetPathFromData)
local splitDottedPath = require(SduiCoreSystem.ClientBinding.splitDottedPath)
local SduiDataBindingContentType = require(SduiCoreSystem.ClientBinding.SduiDataBindingContentType)
local SduiClientBindingTypes = require(SduiCoreSystem.ClientBinding.SduiClientBindingTypes)
local ProtoVariableMapper = require(SduiCoreSystem.ClientBinding.ProtoVariableMapper)
local defaultHydrationIdPaths = require(SduiCoreSystem.ClientBinding.defaultHydrationIdPaths)

local function buildDataBindingSourcesForTemplate(p, items)
	local dataBindingSourcesForTemplate = {}

	for _, item in items do
		local contentType = ProtoVariableMapper.mapHydrationContentTypeToLua(item.content_type)
		if not contentType then
			error(`Unsupported contentType {item.content_type}`)
		end

		local kind = item.id_binding and item.id_binding.kind and item.id_binding.kind.type
		local value = item.id_binding and item.id_binding.kind and item.id_binding.kind.value
		local id

		if kind == "literal" and value then
			id = value
		elseif kind == "input_path" and value then
			local result = splitDottedPath(value)
			local path, v = tryGetPathFromData(p, result)
			if path and v ~= nil then
				id = v
			else
				error(`Unable to resolve path from inputPath: {value} in data`)
			end
		else
			local defaultHydrationIdPath = defaultHydrationIdPaths[contentType]
			if defaultHydrationIdPath then
				local path, v = tryGetPathFromData(p, defaultHydrationIdPath)
				if path and v ~= nil then
					id = v
				else
					local text = table.concat(defaultHydrationIdPath, ",")
					error(`Unable to resolve default path: {text} in data for contentType {contentType}`)
				end
			else
				error(`Unable to find default for unknown contentType: {contentType}`)
			end
		end

		local key = if item.alias and item.alias ~= "" then item.alias else contentType
		dataBindingSourcesForTemplate[key] = {
			contentType = contentType,
			id = id,
			fetchIfMissing = item.client_fetch,
		}
	end

	return dataBindingSourcesForTemplate
end

return buildDataBindingSourcesForTemplate