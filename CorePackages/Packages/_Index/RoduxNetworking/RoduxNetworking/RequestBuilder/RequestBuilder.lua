local parent = script.Parent
local Cryo = require(parent.Cryo)

local class = {}
class.__index = class

function class:new(p, delimiter)
	return setmetatable({
		ids = class.makeArray(p),
		delimiter = delimiter,
	}, self)
end

function class:setIds(ids)
	self.ids = class.makeArray(ids)
end

function class.makeArray(p)
	if type(p) == "table" then
		return p
	end
	return { p }
end

function class:__tostring(): string
	return table.concat(self.ids, self.delimiter)
end

local RequestBuilder = {}
RequestBuilder.__index = RequestBuilder

function RequestBuilder.new(text: string, additionalData)
	local self = {
		baseUrl = text:gsub("/*$", ""),

		args = {},
		pathElements = {},
		configurableIds = nil,
		namedIds = {},
		idsDelimiter = ",",
		options = {
			queryArgs = nil,
			postBody = nil,
			headers = nil,
		},
		useExpandedForm = {},
		statusIds = nil,
		additionalData = additionalData or {},
	}

	setmetatable(self, RequestBuilder)

	return self
end

function RequestBuilder:path(pathElement: string)
	pathElement = pathElement:gsub("^/", ""):gsub("/$", "")
	table.insert(self.pathElements, pathElement)
	return self
end

function RequestBuilder:id(namedId, p)
	if not p and #self.pathElements < 1 then
		warn("Cannot name id or ids because there is no leading path segment and no name is provided")
	end
	local key = p or self.pathElements[#self.pathElements]
	self.namedIds[key] = namedId

	self.configurableIds = class:new(namedId, self.idsDelimiter)
	table.insert(self.pathElements, self.configurableIds)
	return self
end

function RequestBuilder:queryArgWithIds(key, p)
	local joined = Cryo.List.join(p, self.namedIds[key] or {})
	self.namedIds[key] = joined
	self.configurableIds = class:new(joined, self.idsDelimiter)
	self.args = Cryo.Dictionary.join(self.args, { [key] = self.configurableIds })
	return self
end

function RequestBuilder:expandedQueryArgsWithIds(key, p)
	self.useExpandedForm[key] = true
	self:queryArgWithIds(key, p)
	return self
end

function RequestBuilder:queryArgs(p)
	self.args = Cryo.Dictionary.join(self.args, p)
	self.options.queryArgs = Cryo.Dictionary.join(p, self.options.queryArgs or {})
	return self
end

function RequestBuilder:body(postBody)
	self.options.postBody = postBody
	return self
end

function RequestBuilder:headers(headers)
	self.options.headers = headers
	return self
end

function RequestBuilder:makeKeyMapper()
	return function(p)
		return self:getStatusIds() and self:makeStatusUrl(p) or self:makeNamedIdsUrl(p)
	end
end

function RequestBuilder:_normalize(text): (string, number)
	return text:gsub("/+", "/")
end

function RequestBuilder:makeUri()
	local text = ""
	for _, pathElement in ipairs(self.pathElements) do
		text ..= "/" .. tostring(pathElement)
	end
	return self:_normalize(text)
end

local function concatArguments(text: string, p: string, arg, flag: boolean?)
	if flag then
		for _, id in pairs(arg.ids) do
			text = concatArguments(text, p, id)
		end
	else
		local text2 = tostring(p) .. "=" .. tostring(arg)
		if text:len() > 1 then
			text ..= "&" .. text2
		else
			text = text2
		end
	end

	return text
end

function RequestBuilder:makeQueryArgs(ids, flag: boolean?)
	self:_plugInConfigurableIds(ids)
	local v = ""
	for k, arg in pairs(self.args) do
		if flag and self.namedIds[k] or not flag then
			v = concatArguments(v, k, arg, self.useExpandedForm[k])
		end
	end

	if v:len() > 1 then
		return "?" .. v
	end
	return ""
end

function RequestBuilder:makeUrl(ids, flag: boolean?)
	self:_plugInConfigurableIds(ids)
	return self.baseUrl .. self:makeUri() .. self:makeQueryArgs(ids, flag)
end

function RequestBuilder:makeStatusUrl(p)
	local text = self.baseUrl .. self:makeUri()
	if not p then
		return text
	end
	local v = type(p) == "table" and p or { p }
	local text2 = ""
	for i, v2 in pairs(v) do
		text2 = i > 1 and text2 .. "&" .. v2 or v2
	end

	return text .. "?" .. text2
end

function RequestBuilder:makeNamedIdsUrl(ids)
	return self:makeUrl(ids, true)
end

function RequestBuilder:makeOptions()
	return self.options
end

function RequestBuilder:_plugInConfigurableIds(ids)
	if ids ~= nil and self.configurableIds then
		self.configurableIds:setIds(ids)
	end
end

function RequestBuilder:getIds()
	if self.configurableIds and self.configurableIds.ids then
		return self.configurableIds.ids
	elseif self.statusIds then
		return self.statusIds
	end
	return {}
end

function RequestBuilder:getNamedIds()
	return self.namedIds
end

function RequestBuilder:setStatusIds(statusIds)
	if self.configurableIds then
		warn("Cannot set statusIds because ids already provided in URl")
		return self
	end
	self.statusIds = Cryo.List.join(self.statusIds or {}, statusIds)
	return self
end

function RequestBuilder:getStatusIds()
	if self.configurableIds then
		return nil
	end
	return self.statusIds
end

function RequestBuilder:getAdditionalData()
	return self.additionalData or {}
end

return RequestBuilder