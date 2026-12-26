local SduiCoreSystem = script:FindFirstAncestor("SduiCoreSystem")

local ProtoVariableMapper = require(SduiCoreSystem.ClientBinding.ProtoVariableMapper)
local SduiClientBindingTypes = require(SduiCoreSystem.ClientBinding.SduiClientBindingTypes)

local v = table.freeze({})
local v2 = table.freeze({})

local nameSet = table.freeze({
	NestedComponentProp = true,
	LazyNestedComponentProp = true,
})

local nameSet2 = table.freeze({
	NestedComponentListProp = true,
	LazyNestedComponentListProp = true,
})

local object = setmetatable({}, { __mode = "k" })
local function readClientHints(key)
	local value = key.kind and key.kind.value
	local data = value and value.shared and value.shared.data
	if type(data) ~= "table" then
		return v
	end
	local client_hintSet = {}
	for _, v3 in data do
		local client_hints = if type(v3) == "table" then v3.client_hints else nil
		if type(client_hints) == "table" then
			for _, client_hint in client_hints do
				if type(client_hint) == "string" then
					client_hintSet[client_hint] = true
				end
			end
		end
	end
	return if next(client_hintSet) then table.freeze(client_hintSet) else v
end

local function subtreeCanCarryHint(kind): boolean
	if type(kind) ~= "table" then
		return false
	end
	for k, item in kind do
		if k == "client_hints" and type(item) == "table" then
			for _, v in item do
				if type(v) == "string" then
					return true
				end
			end
		elseif k == "roblox_component" and type(item) == "string" and item ~= "" then
			return true
		elseif k == "descriptor" then
			local name = if type(item) == "table" then item.name else nil
			if type(name) == "string" and nameSet2[name] then
				return true
			end
		elseif type(item) == "table" and subtreeCanCarryHint(item) then
			return true
		end
	end
	return false
end

local function unwrapOneof(p)
	local v = p
	while type(v) == "table" do
		local oneof_prop = v.oneof_prop
		local value = if type(oneof_prop) == "table" then oneof_prop.value else nil
		if value == nil then
			break
		end
		v = value
	end
	return v
end

local function isComponentPropToFollow(unwrappedOneof) -- 1 equivalent call inferred from this helper
	local descriptor = unwrappedOneof.descriptor
	local name = if type(descriptor) == "table" then descriptor.name else nil
	if type(name) ~= "string" then
		return false
	end
	if nameSet2[name] then
		return true
	end
	return nameSet[name] == true and subtreeCanCarryHint(unwrappedOneof.kind)
end

local function readComponentPropNames(key)
	local value = key.kind and key.kind.value
	local props = value and value.props
	if type(props) ~= "table" then
		return v2
	end
	local mappedPropNames = {}
	for k, v in props do
		local unwrappedOneof = unwrapOneof(v)
		if type(unwrappedOneof) == "table" and isComponentPropToFollow(unwrappedOneof) then -- inferred equivalent call
			table.insert(mappedPropNames, (ProtoVariableMapper.mapPropName(k)))
		end
	end
	if #mappedPropNames == 0 then
		return v2
	end
	table.sort(mappedPropNames)
	return table.freeze(mappedPropNames)
end

local function stampTraits(state, key)
	local v = object[key]
	if v == nil then
		v = { clientHints = readClientHints(key), componentPropNames = readComponentPropNames(key) }
		object[key] = v
	end
	state.clientHints = v.clientHints
	state.componentPropNames = v.componentPropNames
end

return { stampTraits = stampTraits }