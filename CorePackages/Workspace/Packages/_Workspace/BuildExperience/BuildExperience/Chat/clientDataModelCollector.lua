local function defaultDependencies()
	local Players = game:GetService("Players")
	return {
		gameId = game.GameId,
		root = game,
		players = Players,
		localPlayer = Players.LocalPlayer,
		getService = function(childName: string)
			local success, service = pcall(game.GetService, game, childName)
			if success then
				return service
			end
			return game:FindFirstChild(childName)
		end,
		getReflectionProperties = function(className: string)
			local ReflectionService = game:GetService("ReflectionService")
			return ReflectionService:GetPropertiesOfClass(className, {})
		end,
	}
end

local function safeGetChildren(p) -- 6 equivalent calls inferred from this helper
	local success, children = pcall(p.GetChildren, p)
	return if success and typeof(children) == "table" then children else {}
end

local function escapePathSegment(name: string) -- 1 equivalent call inferred from this helper
	if name == "" then
		return "%00"
	end
	return name:gsub("%%", "%%25"):gsub("%.", "%%2E"):gsub("%[", "%%5B"):gsub("%]", "%%5D")
end

local function unescapePathSegment(text: string) -- 1 equivalent call inferred from this helper
	if text == "%00" then
		return ""
	end
	return text:gsub("%%2E", "."):gsub("%%5B", "["):gsub("%%5D", "]"):gsub("%%25", "%%")
end

local function getChildPathEntries(p)
	local instances = safeGetChildren(p) -- inferred equivalent call
	local counts = {}
	for _, instance in instances do
		counts[instance.Name] = (counts[instance.Name] or 0) + 1
	end
	local byName = {}
	local childPathEntries = {}
	for _, instance in instances do
		local name = instance.Name
		local v = (byName[name] or 0) + 1
		byName[name] = v
		local text = if counts[name] > 1 then `[{v}]` else ""
		table.insert(childPathEntries, {
			instance = instance,
			segment = escapePathSegment(name) .. text, -- inferred equivalent call
		})
	end
	return childPathEntries
end

local function formatChildSegment(instance) -- 2 equivalent calls inferred from this helper
	if instance.Parent ~= nil then
		for _, childPathEntry in getChildPathEntries(instance.Parent) do
			if childPathEntry.instance == instance then
				return childPathEntry.segment
			end
		end
	end
	return escapePathSegment(instance.Name)
end

local function appendPathSegment(path: string, segment: string): string -- 3 equivalent calls inferred from this helper
	return if path == "" then segment else `{path}.{segment}`
end

local function splitPath(text: string)
	local text2 = text:gsub("^game%.", ""):gsub("^game$", "")
	local result = {}
	for match in string.gmatch(text2, "[^%.]+") do
		if match ~= "" then
			table.insert(result, match)
		end
	end
	return result
end

local function parsePathSegment(text: string) -- 2 equivalent calls inferred from this helper
	local match, match2 = string.match(text, "^(.*)%[(%d+)%]$")
	return unescapePathSegment(match or text), tonumber(match2) or 1 -- inferred equivalent call
end

local function findChild(p, pathSegment: string, p2: number) -- 1 equivalent call inferred from this helper
	local count = 0
	for _, v in safeGetChildren(p) do -- inferred equivalent call
		if v.Name == pathSegment then
			count += 1
			if count == p2 then
				return v
			end
		end
	end
	return nil
end

local function resolvePath(text: string?, data)
	if text == nil or text == "" or string.lower(text) == "game" then
		return data.root, ""
	end

	local result = splitPath(text)
	if #result == 0 then
		return data.root, ""
	end

	local pathSegment = parsePathSegment(result[1]) -- inferred equivalent call
	local service = data.getService(pathSegment)
	if service == nil then
		return nil, nil
	end
	local formattedChildSegment = formatChildSegment(service) -- inferred equivalent call
	for i = 2, #result do
		local pathSegment2, v = parsePathSegment(result[i]) -- inferred equivalent call

		local localPlayer
		if service == data.players and pathSegment2 == "LocalPlayer" then
			localPlayer = data.localPlayer
		else
			localPlayer = findChild(service, pathSegment2, v) -- inferred equivalent call
		end

		if localPlayer == nil then
			return nil, nil
		end
		service = localPlayer
		if service == data.localPlayer then
			formattedChildSegment = `{formattedChildSegment}.LocalPlayer`
		else
			formattedChildSegment = appendPathSegment(formattedChildSegment, formatChildSegment(service)) -- inferred equivalent call
		end
	end
	return service, formattedChildSegment
end

local function getDisplayPath(p, p2): string
	local list = {}
	local v = p
	while v ~= nil and v ~= p2.root do
		if v == p2.localPlayer then
			table.insert(list, 1, "LocalPlayer")
			table.insert(list, 1, "Players")
			return table.concat(list, ".")
		end
		table.insert(list, 1, formatChildSegment(v))
		v = v.Parent
	end
	return if v == p2.root then table.concat(list, ".") else tostring(p)
end

local function getInstancePath(p, p2)
	return getDisplayPath(p, p2 or defaultDependencies())
end

local function resolveInstancePath(text: string, className: string, p)
	local path, v = resolvePath(text, p or defaultDependencies())
	if path == nil or path.ClassName ~= className then
		return nil
	end
	return v
end

local function truncateString(text: string): string
	if #text <= 4096 then
		return text
	end

	local count = 4082
	while count > 0 do
		local byte = string.byte(text, count)
		if byte == nil or byte < 128 or byte >= 192 then
			break
		end
		count -= 1
	end

	local v = 4082
	local byte = if count > 0 then string.byte(text, count) else nil
	if byte ~= nil then
		local v2
		if byte < 128 then
			v2 = 1
		elseif byte < 224 then
			v2 = 2
		elseif byte < 240 then
			v2 = 3
		elseif byte < 248 then
			v2 = 4
		else
			v2 = 1
		end

		if count + v2 - 1 > 4082 then
			v = count - 1
		end
	end

	return string.sub(text, 1, math.max(v, 0)) .. "...<truncated>"
end

local function serializeValue(value, p, value2: number?)
	local typeName = typeof(value)
	if typeName == "nil" or typeName == "boolean" then
		return value
	elseif typeName == "string" then
		return truncateString(value)
	elseif typeName == "number" then
		return if value == value and value ~= math.huge and value ~= -math.huge then value else tostring(value)
	elseif typeName == "Instance" then
		return getDisplayPath(value, p)
	elseif typeName == "table" then
		local v = value2 or 0
		if v >= 2 then
			return "<table>"
		end
		local serializedValues = {}
		local count = 0
		for k, value3 in value do
			count += 1
			if count > 50 then
				serializedValues.__truncated = true
				break
			end
			serializedValues[truncateString(tostring(k))] = serializeValue(value3, p, v + 1)
		end
		return serializedValues
	end

	local success, result = pcall(tostring, value)
	return if success then truncateString(result) else `<unserializable {typeName}>`
end

local function countDescendants(path)
	local count = 10000
	local result = safeGetChildren(path) -- inferred equivalent call
	local list = {}
	local found = false
	for _, v in result do
		if count <= #list then
			found = true
			break
		end
		table.insert(list, v)
	end
	local count2 = 0

	while #list > 0 and count > 0 do
		local v = table.remove(list)
		count2 += 1
		count -= 1
		for _, v2 in safeGetChildren(v) do -- inferred equivalent call
			if count <= #list then
				found = true
				break
			end
			table.insert(list, v2)
		end
	end

	return count2, found or #list > 0
end

local function countDescendantsByInstance(instance)
	local sums = {}
	local byInstance = {}
	local list = {
		{
			instance = instance,
			expanded = false,
		},
	}
	local count = 1
	local found = false

	while #list > 0 do
		local v = table.remove(list)
		if v == nil then
			break
		end
		if v.expanded then
			local sum = 0
			local keys = byInstance[v.instance] or {}
			for _, key in keys do
				sum += 1 + (sums[key] or 0)
			end
			sums[v.instance] = sum
		else
			local result = safeGetChildren(v.instance) -- inferred equivalent call
			byInstance[v.instance] = result
			table.insert(list, {
				instance = v.instance,
				expanded = true,
			})
			for i = #result, 1, -1 do
				if count >= 10000 then
					found = true
					break
				end
				count += 1
				table.insert(list, {
					instance = result[i],
					expanded = false,
				})
			end
		end
	end
	return sums, found
end

local function summarizeChildren(path, path2: string)
	local childPathEntries = getChildPathEntries(path)
	local immediateChildren = {}
	for i, childPathEntry in childPathEntries do
		if i > 100 then
			break
		end
		table.insert(immediateChildren, {
			className = childPathEntry.instance.ClassName,
			path = appendPathSegment(path2, childPathEntry.segment), -- inferred equivalent call
		})
	end

	local totalDescendants, v = countDescendants(path)
	local truncated = #childPathEntries > #immediateChildren or v
	return {
		immediateChildren = immediateChildren,
		childrenCount = #childPathEntries,
		totalDescendants = totalDescendants,
		truncated = truncated,
	}, truncated
end

local function getPropertyNames(path, p)
	local names = {}
	local nameSet = {}

	local function addName(name) -- 1 equivalent call inferred from this helper
		if typeof(name) == "string" and name ~= "" and not nameSet[name] and #names < 256 then
			nameSet[name] = true
			table.insert(names, name)
		end
	end

	for _, reflectionProperty in p.getReflectionProperties(path.ClassName) do
		if typeof(reflectionProperty) == "table" then
			addName(reflectionProperty.Name) -- inferred equivalent call
		end
	end

	table.sort(names)
	return names
end

local function collectProperties(path, data)
	local serializedValues = {}
	for _, propertyName in getPropertyNames(path, data) do
		local success, result = pcall(function()
			return path[propertyName]
		end)
		if success and result ~= nil then
			serializedValues[propertyName] = serializeValue(result, data)
		end
	end
	return serializedValues
end

local function collectAttributes(path, data)
	local success, attributes = pcall(path.GetAttributes, path)
	if not success or typeof(attributes) ~= "table" then
		return {}
	end

	local serializedValues = {}
	local keys = {}
	for key in attributes do
		table.insert(keys, key)
	end
	table.sort(keys)
	for i, key in keys do
		if i > 100 then
			break
		end
		local attribute = attributes[key]
		serializedValues[key] = serializeValue(attribute, data)
	end
	return serializedValues
end

local function invalidInput(message: string) -- 1 equivalent call inferred from this helper
	return {
		status = "invalid_input",
		message = message,
	}
end

local function notInGame() -- 2 equivalent calls inferred from this helper
	return { status = "not_in_game", message = "The user is not in the game." }
end

local function notFound(path: string) -- 2 equivalent calls inferred from this helper
	return {
		status = "not_found",
		path = path,
		message = "No instance exists at the requested path.",
	}
end

local function getOptionalString(value, key: string) -- 4 equivalent calls inferred from this helper
	if typeof(value) ~= "table" then
		return nil
	end
	local entry = value[key]
	return if typeof(entry) == "string" and entry ~= "" then entry else nil
end

local function getBoundedInteger(dict, key: string, p: number, min: number, max: number): number -- 2 equivalent calls inferred from this helper
	if typeof(dict) ~= "table" or typeof(dict[key]) ~= "number" then
		return p
	end
	return math.clamp(math.floor(dict[key]), min, max)
end

local function getKeywords(p)
	local optionalString = getOptionalString(p, "keywords") -- inferred equivalent call
	if optionalString == nil then
		return {}
	end

	local result = {}
	for match in string.gmatch(string.lower(optionalString), "[^,%s]+") do
		table.insert(result, match)
	end
	return result
end

local function matchesFilters(instance, optionalString: string?, keywords): boolean
	if optionalString ~= nil then
		local success, result = pcall(instance.IsA, instance, optionalString)
		if not success or not result then
			return false
		end
	end

	local name = string.lower(instance.Name)
	for _, pattern in keywords do
		if not string.find(name, pattern, 1, true) then
			return false
		end
	end
	return true
end

local function makeSearchMatch(instance, path: string)
	local parent = instance.Parent
	return {
		_instance = instance,
		name = instance.Name,
		className = instance.ClassName,
		path = path,
		parentName = if parent ~= nil then parent.Name else nil,
		childrenCount = #safeGetChildren(instance), -- inferred equivalent call
	}
end

local function searchClientDataModel(p, p2)
	local data = p2 or defaultDependencies()
	if data.gameId == 0 then
		return notInGame() -- inferred equivalent call
	end
	local optionalString = getOptionalString(p, "path") -- inferred equivalent call
	local path, path2 = resolvePath(optionalString, data)
	if path == nil or path2 == nil then
		return notFound(optionalString or "") -- inferred equivalent call
	end

	local boundedInteger = getBoundedInteger(p, "max_depth", 3, 0, 10) -- inferred equivalent call
	local boundedInteger2 = getBoundedInteger(p, "head_limit", 200, 1, 200) -- inferred equivalent call
	local optionalString2 = getOptionalString(p, "instance_type") -- inferred equivalent call
	local keywords = getKeywords(p)

	local list = {}
	if path2 == "" then
		for _, childPathEntry in getChildPathEntries(path) do
			table.insert(list, {
				instance = childPathEntry.instance,
				path = childPathEntry.segment,
				depth = 1,
			})
		end
	else
		table.insert(list, {
			instance = path,
			path = path2,
			depth = 0,
		})
	end

	local matches = {}
	local totalFound = 0
	local count = 0
	local i = 1
	local truncated = false

	while i <= #list do
		if count >= 10000 then
			truncated = true
			break
		end

		local item = list[i]
		i += 1
		count += 1

		if matchesFilters(item.instance, optionalString2, keywords) then
			totalFound += 1
			if boundedInteger2 > #matches then
				table.insert(matches, makeSearchMatch(item.instance, item.path))
			else
				truncated = true
			end
		end

		if boundedInteger > item.depth then
			for _, childPathEntry in getChildPathEntries(item.instance) do
				local v = #list - i + 1
				if count + v >= 10000 then
					truncated = true
					break
				end
				table.insert(list, {
					instance = childPathEntry.instance,
					path = appendPathSegment(item.path, childPathEntry.segment), -- inferred equivalent call
					depth = item.depth + 1,
				})
			end
		end
	end

	if #matches > 0 then
		local sums, found = countDescendantsByInstance(path)
		for _, match in matches do
			match.totalDescendants = sums[match._instance] or 0
			match._instance = nil
		end
		truncated = truncated or found
	end

	return {
		status = "ok",
		matches = matches,
		count = #matches,
		totalFound = totalFound,
		truncated = truncated,
	}
end

local function inspectClientInstance(p, p2)
	local data = p2 or defaultDependencies()
	if data.gameId == 0 then
		return notInGame() -- inferred equivalent call
	end
	local optionalString = getOptionalString(p, "path") -- inferred equivalent call
	if optionalString == nil then
		return invalidInput("path is required") -- inferred equivalent call
	end

	local path, path2 = resolvePath(optionalString, data)
	if path == nil or path2 == nil then
		return notFound(optionalString) -- inferred equivalent call
	end

	local children = summarizeChildren(path, path2)
	return {
		status = "ok",
		instance = {
			name = path.Name,
			className = path.ClassName,
			path = path2,
			properties = collectProperties(path, data),
			attributes = collectAttributes(path, data),
			children = children,
		},
	}
end

return {
	NOT_IN_GAME_MESSAGE = "The user is not in the game.",
	NOT_FOUND_MESSAGE = "No instance exists at the requested path.",
	getInstancePath = getInstancePath,
	resolveInstancePath = resolveInstancePath,
	searchClientDataModel = searchClientDataModel,
	inspectClientInstance = inspectClientInstance,
}