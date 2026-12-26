local Package = script.Parent.Parent
local LuauPolyfill = require(Package.LuauPolyfill)
local Array = LuauPolyfill.Array
local Boolean = LuauPolyfill.Boolean
local Object = LuauPolyfill.Object

local GetDirectives = {}
local GraphQL = require(Package.GraphQL)

local getArgumentValues = require(script.Parent.getArgumentValues).getArgumentValues

local function getDirectivesInExtensions(p, p2)
	local v = if p2 ~= nil then p2 else { "directives" }
	return (Array.reduce(
		v,
		function(dict, key)
			return if dict == Object.None or dict == nil then nil else dict[key]
		end,
		if typeof(p) == "table" and p.extensions then p.extensions else Object.None
	))
end

GetDirectives.getDirectivesInExtensions = getDirectivesInExtensions
local function _getDirectiveInExtensions(p, name: string)
	local filtered = Array.filter(p, function(p)
		return p.name == name
	end)

	if #filtered == 0 then
		return nil
	end
	return (Array.map(filtered, function(p)
		return if p.args ~= nil then p.args else {}
	end))
end

local function getDirectiveInExtensions(p, name: string, p2)
	local v = if p2 ~= nil then p2 else { "directives" }
	local reduced = Array.reduce(
		v,
		function(dict, key)
			return if dict == Object.None or dict == nil then nil else dict[key]
		end,
		if typeof(p) == "table" and p.extensions then p.extensions else Object.None
	)

	if reduced == nil then
		return nil
	end
	if Boolean.toJSBoolean(Array.isArray(reduced)) then
		return _getDirectiveInExtensions(reduced, name)
	end

	local list = {}

	for _, list2 in Object.entries(reduced) do
		local name2, args = table.unpack(list2, 1, 2)
		if Boolean.toJSBoolean(Array.isArray(args)) then
			for _, args2 in args do
				table.insert(list, { name = name2, args = args2 })
			end
		else
			table.insert(list, { name = name2, args = args })
		end
	end

	return _getDirectiveInExtensions(list, name)
end
GetDirectives.getDirectiveInExtensions = getDirectiveInExtensions
function GetDirectives.getDirectives(self, p, p2)
	local v = if p2 ~= nil then p2 else { "directives" }
	local directivesInExtensions = getDirectivesInExtensions(p, v)
	if directivesInExtensions ~= nil and #directivesInExtensions > 0 then
		return directivesInExtensions
	end

	local directives
	if Boolean.toJSBoolean(if Boolean.toJSBoolean(self) then self.getDirectives else self) then
		directives = self:getDirectives()
	else
		directives = {}
	end
	local reduced = Array.reduce(directives, function(dict, value)
		dict[tostring(value.name)] = value
		return dict
	end, {})
	local list = {}
	if Boolean.toJSBoolean(p.astNode) then
		table.insert(list, p.astNode)
	end

	if Array.indexOf(Object.keys(p), "extensionASTNodes") ~= -1 and Boolean.toJSBoolean(p.extensionASTNodes) then
		list = Array.concat({}, list, p.extensionASTNodes)
	end

	local result = {}
	for _, item in list do
		if not Boolean.toJSBoolean(item.directives) then
			continue
		end
		for _, directive in item.directives do
			local entry = reduced[tostring(directive.name.value)]
			if Boolean.toJSBoolean(entry) then
				table.insert(result, {
					name = directive.name.value,
					args = getArgumentValues(entry, directive),
				})
			end
		end
	end

	return result
end

function GetDirectives.getDirective(self, p, name: string, p2)
	local v = if p2 ~= nil then p2 else { "directives" }
	local directiveInExtensions = getDirectiveInExtensions(p, name, v)
	if directiveInExtensions ~= nil then
		return directiveInExtensions
	end

	local directive
	if Boolean.toJSBoolean(if Boolean.toJSBoolean(self) then self.getDirective else self) then
		directive = self:getDirective(name)
	end

	if directive == nil then
		return nil
	end

	local list = {}
	if Boolean.toJSBoolean(p.astNode) then
		table.insert(list, p.astNode)
	end

	if Array.indexOf(Object.keys(p), "extensionASTNodes") ~= -1 and Boolean.toJSBoolean(p.extensionASTNodes) then
		list = Array.concat({}, list, p.extensionASTNodes)
	end

	local argumentValues = {}
	for _, item in list do
		if not Boolean.toJSBoolean(item.directives) then
			continue
		end
		for _, directive2 in item.directives do
			if directive2.name.value == name then
				table.insert(argumentValues, getArgumentValues(directive, directive2))
			end
		end
	end

	if not Boolean.toJSBoolean(#argumentValues) then
		return nil
	end
	return argumentValues
end

return GetDirectives