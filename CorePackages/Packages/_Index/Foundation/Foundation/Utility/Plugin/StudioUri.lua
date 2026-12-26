local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local Dash = require(parent.Dash)
local join = Dash.join

local v = {}
local StudioUri = {}

function StudioUri.equals(a, b): boolean
	if rawequal(a, b) then
		return true
	end
	return a.DataModel == b.DataModel
		and a.PluginType == b.PluginType
		and a.PluginId == b.PluginId
		and a.Category == b.Category
		and a.ItemId == b.ItemId
end

StudioUri.RESTRICTED_Mt = table.freeze({
	__eq = function(a, b)
		return StudioUri.equals(a, b)
	end,
})

function StudioUri.wrap(value)
	if table.isfrozen(value) and getmetatable(value) == StudioUri.RESTRICTED_Mt then
		return value
	end

	if table.isfrozen(value) then
		value = table.clone(value)
	end
	return table.freeze(setmetatable(value, StudioUri.RESTRICTED_Mt))
end

function StudioUri.join(a, b)
	return StudioUri.wrap(join(a, b))
end

function StudioUri.toString(p): string
	local texts = table.create(5)
	local v2 = p or v
	if not v2 then
		return ""
	end

	if v2.DataModel then
		table.insert(texts, `DataModel:{v2.DataModel}`)
	end
	if v2.PluginType then
		table.insert(texts, `PluginType:{v2.PluginType}`)
	end
	if v2.PluginId then
		table.insert(texts, `PluginId:{v2.PluginId}`)
	end
	if v2.Category then
		table.insert(texts, `Category:{v2.Category}`)
	end
	if v2.ItemId then
		table.insert(texts, `ItemId:{v2.ItemId}`)
	end

	return table.concat(texts, ", ")
end

function StudioUri.child(p, p2: string)
	return StudioUri.join(p, {
		ItemId = if p.ItemId then `{p.ItemId}/{p2}` else p2,
	})
end

function StudioUri.isNull(p): boolean
	return p.DataModel == "Null"
end

function StudioUri.isValid(p): boolean
	return type(p) == "table"
end

function StudioUri.isStudioUri(data): boolean
	if type(data) ~= "table" then
		return false
	end
	return data.DataModel ~= nil
		or data.PluginType ~= nil
		or data.PluginId ~= nil
		or data.Category ~= nil
		or data.ItemId ~= nil
end

function StudioUri.fromAction(pluginId: string, itemId: string)
	return StudioUri.wrap({
		DataModel = "Standalone",
		PluginId = pluginId,
		Category = "Actions",
		ItemId = itemId,
	})
end

function StudioUri.fromSetting(pluginId: string, itemId: string)
	return StudioUri.wrap({
		DataModel = "Standalone",
		PluginId = pluginId,
		Category = "Settings",
		ItemId = itemId,
	})
end

function StudioUri.fromWidget(pluginId: string, itemId: string)
	return StudioUri.wrap({
		DataModel = "Standalone",
		PluginId = pluginId,
		Category = "Widgets",
		ItemId = itemId,
	})
end

function StudioUri.fromPanel(pluginId: string, itemId: string)
	return StudioUri.wrap({
		DataModel = "Standalone",
		PluginId = pluginId,
		Category = "Panels",
		ItemId = itemId,
	})
end

return StudioUri