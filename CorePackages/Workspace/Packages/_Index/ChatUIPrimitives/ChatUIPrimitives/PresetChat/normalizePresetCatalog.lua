local ChatUIPrimitives = script:FindFirstAncestor("ChatUIPrimitives")
local parent = ChatUIPrimitives.Parent
local t = require(parent.t)

local EngineFeaturePresetChatUseExpressionTrayOptionsEndpoint = require(parent.SharedFlags).EngineFeaturePresetChatUseExpressionTrayOptionsEndpoint
local Types = require(script.Parent.Types)

local union = t.union(t.literal("Enabled"), t.literal("ReadOnly"), t.literal("Disabled"))

local interface = t.interface({
	categories = t.array(t.interface({
		[EngineFeaturePresetChatUseExpressionTrayOptionsEndpoint and "contents" or "messages"] = t.array(
			t.interface({
				[EngineFeaturePresetChatUseExpressionTrayOptionsEndpoint and "text" or "value"] = t.string,
				presetId = t.string,
			})
		),
	})),
})

local function normalizePresetCatalog(data)
	if type(data) ~= "table" then
		return nil
	end

	local accessLevel
	if EngineFeaturePresetChatUseExpressionTrayOptionsEndpoint then
		accessLevel = data.status
	else
		accessLevel = data.accessLevel
	end
	if not union(accessLevel) then
		return nil
	end

	local version = data.version

	if
		not EngineFeaturePresetChatUseExpressionTrayOptionsEndpoint
		and accessLevel ~= "Disabled"
		and (type(version) ~= "string" or version == "")
	then
		return nil
	end

	local categoryGroups = {}
	if type(data.categoryGroups) == "table" then
		for _, categoryGroup in data.categoryGroups do
			if interface(categoryGroup) then
				table.insert(categoryGroups, categoryGroup)
			end
		end
	end

	return {
		accessLevel = accessLevel,
		categoryGroups = categoryGroups,
		version = if type(version) == "string" then version else "",
	}
end

return normalizePresetCatalog